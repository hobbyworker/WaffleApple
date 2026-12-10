import CoreGraphics
import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 모서리 팔레트 — 창을 끌어 모서리에서 잠깐 멈추면 자리가 펼쳐지고, 타일 위에서 놓으면 그 자리로 간다. 여기서는 그렇게 놓은
/// 창이 전해지는지를 본다. macOS 의 배치는 하지 않는 것이 처음이다 — 포인터가 정한다(미리 보기를 보는 시험만 켠다). 컨트롤러가
/// 스스로 도는 일(끌기를 들여다보기 · 놓기 전의 기다림)은 한 번 양보하는 것으로 기다린다. 컨트롤러는 마우스를 약하게 붙잡으므로 시험이
/// 끝날 때까지 쥐고 있는다.
@MainActor
struct CornerPaletteControllerTests {
    final class Palette: CornerPalettePresenter {
        var shownAt: CGRect?
        func show(at frame: CGRect) { shownAt = frame }
        func hide() { shownAt = nil }
        func showPreview(_ frame: CGRect) {}
        func hidePreview() {}
    }

    final class Told: PlacementNotice, FailureFeedback {
        var placements = 0
        var noes = 0
        func placed() { placements += 1 }
        func sayNo() { noes += 1 }
    }

    /// The controller's clock, moved by the tests.
    final class Clock {
        var now: Duration = .zero
    }

    private let windows = FakeWindows(frame: CGRect(x: 400, y: 300, width: 800, height: 600))
    private let screens = FakeScreens(SampleScreens.primary)
    private let mouse = FakeMouse()
    private let presenter = Palette()
    private let told = Told()
    private let clock = Clock()
    private let tiling = FakeTiling()

    private func makeController() -> CornerPaletteController {
        let store = FakeSettings()
        let grid = GridSettings(store: store)
        tiling.untiled = Set(ScreenSpot.allCases)
        let palette = CornerPaletteUseCase(windows: windows, screens: screens, tiling: tiling, mouse: mouse,
                                           settings: CornerPaletteSettings(store: store, places: FakeCornerPlaces(),
                                                                           newID: UUID.init),
                                           grid: grid)
        let controller = CornerPaletteController(palette: palette, grid: grid, feedback: told, placements: told,
                                                 now: { [clock] in clock.now }, sleep: { _ in await Task.yield() })
        controller.presenter = presenter
        controller.start()
        return controller
    }

    /// Lets the controller's own work run — until `done`, and a few hundred turns at most, so a broken rule fails and
    /// never hangs.
    private func settle(until done: () -> Bool = { false }) async {
        for _ in 0..<300 {
            if done() { return }
            await Task.yield()
        }
    }

    /// 창을 끌어 왼쪽 위 모서리에서 멈추면 자리가 펼쳐지고, 첫 타일 위에서 놓으면 창이 그리로 간다 — 그렇게 놓은 창은 전해진다.
    @Test
    func lettingGoOverATileSendsTheWindowThere() async {
        let controller = makeController()
        screens.pointer = CGPoint(x: 600, y: 310)
        mouse.send(.pressed)
        screens.pointer = CGPoint(x: 605, y: 312)
        mouse.send(.dragged)
        // The window follows the pointer into the top-left corner and rests there.
        windows.frame = CGRect(x: -195, y: 25, width: 800, height: 600)
        screens.pointer = CGPoint(x: 2, y: 27)
        await settle()
        clock.now += .milliseconds(300)
        await settle { presenter.shownAt != nil }
        guard let shownAt = presenter.shownAt, let tile = controller.model.tileFrames.first else {
            Issue.record("the palette didn't open")
            return
        }
        let over = tile.offsetBy(dx: shownAt.minX, dy: shownAt.minY)
        screens.pointer = CGPoint(x: over.midX, y: over.midY)
        mouse.send(.dragged)
        #expect(controller.model.hovered == 0)
        mouse.send(.released)
        await settle { told.placements > 0 }
        #expect(told.placements == 1 && told.noes == 0)
        #expect(windows.frame?.origin == CGPoint(x: 0, y: 25))
    }

    /// 끌기가 시작된 순간에 창을 못 찾아도, 조금 뒤 포인터 자리에서 찾으면 자리가 펼쳐지고 그 창이 놓인다.
    @Test
    func aWindowFoundAMomentIntoTheDragStillOpensThePalette() async {
        let controller = makeController()
        let frame = windows.frame
        windows.frame = nil                                                     // 첫 순간에는 AX 가 창을 못 찾는다
        screens.pointer = CGPoint(x: 600, y: 310)
        mouse.send(.pressed)
        screens.pointer = CGPoint(x: 605, y: 312)
        mouse.send(.dragged)
        await settle()
        clock.now += .milliseconds(100)
        windows.frame = frame                                                   // 이제 포인터 아래에 있다
        await settle()
        windows.frame = CGRect(x: -195, y: 25, width: 800, height: 600)
        screens.pointer = CGPoint(x: 2, y: 27)
        await settle()
        clock.now += .milliseconds(300)
        await settle { presenter.shownAt != nil }
        guard let shownAt = presenter.shownAt, let tile = controller.model.tileFrames.first else {
            Issue.record("the palette didn't open")
            return
        }
        let over = tile.offsetBy(dx: shownAt.minX, dy: shownAt.minY)
        screens.pointer = CGPoint(x: over.midX, y: over.midY)
        mouse.send(.dragged)
        mouse.send(.released)
        await settle { told.placements > 0 }
        #expect(told.placements == 1 && windows.frame?.origin == CGPoint(x: 0, y: 25))
    }

    /// 바탕화면에서 시작한 끌기가 위에 붙은 창의 제목 띠를 지나 왼쪽 위 모서리에서 멈춰도 펼치지 않는다 — 그 창은 움직이지 않았다.
    @Test
    func aDragThatCrossesAWindowItDoesNotMoveOpensNothing() async {
        let controller = makeController()
        windows.frame = CGRect(x: 0, y: 25, width: 800, height: 600)
        screens.pointer = CGPoint(x: 1500, y: 900)
        mouse.send(.pressed)
        screens.pointer = CGPoint(x: 1490, y: 890)
        mouse.send(.dragged)
        await settle()
        screens.pointer = CGPoint(x: 400, y: 40)                                // 제목 띠를 지난다
        mouse.send(.dragged)
        await settle()
        screens.pointer = CGPoint(x: 2, y: 27)
        mouse.send(.dragged)
        await settle()
        clock.now += .milliseconds(300)
        await settle()
        clock.now += .milliseconds(300)
        await settle()
        #expect(presenter.shownAt == nil)
        #expect(windows.frame == CGRect(x: 0, y: 25, width: 800, height: 600))
        withExtendedLifetime(controller) {}
    }

    /// macOS 의 미리 보기가 떠 있어도(다른 창을 끄는 중일 수 있다) 늦게 찾은 창이 그대로면 펼치지 않는다 — 그 창이 끌려 오면 펼친다.
    @Test
    func aPreviewDoesNotVouchForAWindowFoundLate() async {
        let controller = makeController()
        tiling.untiled = []                                                     // macOS 가 모든 자리에서 배치한다
        screens.pointer = CGPoint(x: 1500, y: 900)
        mouse.send(.pressed)
        screens.pointer = CGPoint(x: 1490, y: 890)
        mouse.send(.dragged)
        await settle()
        screens.pointer = CGPoint(x: 600, y: 310)                               // 시험 창 위를 지난다
        mouse.send(.dragged)
        await settle()
        screens.pointer = CGPoint(x: 2, y: 27)
        mouse.send(.dragged)
        tiling.previewFrame = CGRect(x: 0, y: 25, width: 960, height: 527).insetBy(dx: -15, dy: -15)   // 왼쪽 위 4분의 1
        await settle()
        clock.now += .milliseconds(300)
        await settle()
        clock.now += .milliseconds(300)
        await settle()
        #expect(presenter.shownAt == nil)
        windows.frame = CGRect(x: -195, y: 25, width: 800, height: 600)          // 이제 그 창이 끌려 왔다
        await settle()
        clock.now += .milliseconds(300)
        await settle { presenter.shownAt != nil }
        #expect(presenter.shownAt != nil)
        withExtendedLifetime(controller) {}
    }

    /// 창이 없는 곳에서 시작한 끌기(바탕화면에서 고르기)는 잠시 찾다가 그만둔다 — 그 뒤 창 위를 지나도 잡지 않는다.
    @Test
    func aDragWithNoWindowStopsLookingAfterAMoment() async {
        let controller = makeController()
        let frame = windows.frame
        windows.frame = nil
        screens.pointer = CGPoint(x: 100, y: 900)
        mouse.send(.pressed)
        screens.pointer = CGPoint(x: 110, y: 890)
        mouse.send(.dragged)
        await settle()
        clock.now += .milliseconds(500)
        await settle()
        windows.frame = frame                                                   // 끌기가 창 위로 지나간다
        screens.pointer = CGPoint(x: 600, y: 310)
        mouse.send(.dragged)
        await settle()
        windows.frame = CGRect(x: -195, y: 25, width: 800, height: 600)
        screens.pointer = CGPoint(x: 2, y: 27)
        mouse.send(.dragged)
        await settle()
        clock.now += .milliseconds(300)
        await settle()
        #expect(presenter.shownAt == nil)
        withExtendedLifetime(controller) {}
    }
}
