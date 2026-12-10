import CoreGraphics
import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 모서리 팔레트 — 창을 끌어 모서리에서 잠깐 멈추면 자리가 펼쳐지고, 타일 위에서 놓으면 그 자리로 간다. 여기서는 그렇게 놓은
/// 창이 전해지는지를 본다. macOS 의 배치는 어디서도 하지 않는다 — 포인터가 정한다. 컨트롤러가 스스로 도는 일(끌기를 들여다보기 ·
/// 놓기 전의 기다림)은 한 번 양보하는 것으로 기다린다.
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

    private func makeController() -> CornerPaletteController {
        let store = FakeSettings()
        let grid = GridSettings(store: store)
        let tiling = FakeTiling()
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
}
