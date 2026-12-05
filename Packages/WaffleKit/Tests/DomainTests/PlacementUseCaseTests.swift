import CoreGraphics
import Foundation
import Testing
import Domain
import PortFakes

/// 창을 옮기는 두 유스케이스를 가짜 게이트웨이 위에서 — 권한도 화면도 없이 — 돌린다. 여백과 순환은
/// 설정에서 온다: 처음 그대로면 여백도 순환도 없다.
@MainActor
struct PlacementUseCaseTests {
    private let screens = FakeScreens(ScreenArrangementTests.left, ScreenArrangementTests.primary,
                                      ScreenArrangementTests.right)
    private let store = FakeSettings()

    /// Settings as they start: no margins, no cycling.
    private var settings: GridSettings { GridSettings(store: store) }

    private func cycling() -> GridSettings {
        store.set(true, for: .cyclesScreens)
        return settings
    }

    private func layout(_ id: UUID = UUID()) -> LayoutShortcut {
        LayoutShortcut(id: id, name: "Left half", grid: GridSize(columns: 2, rows: 1),
                       area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1),
                       isEnabled: true, isGlobal: true)
    }

    // MARK: - Layout shortcuts

    @Test
    func aShortcutPlacesTheWindowOnTheScreenItIsOn() {
        let windows = FakeWindows(frame: CGRect(x: 2000, y: 0, width: 500, height: 500))   // on `right`
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        let outcome = useCase.execute(layout()).outcome
        #expect(outcome == .placed(CGRect(x: 1920, y: -400, width: 540, height: 1920)))
    }

    @Test
    func pressingAgainCyclesThroughTheScreens() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        let shortcut = layout()
        var landed: [CGFloat] = []
        for _ in 0..<4 {
            if case .placed(let frame) = useCase.execute(shortcut).outcome {
                landed.append(frame.minX)
            }
        }
        // primary → right → left (wraps) → primary
        #expect(landed == [0, 1920, -1440, 0])
    }

    @Test
    func withoutCyclingTheWindowStaysOnItsScreen() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: settings)
        let shortcut = layout()
        _ = useCase.execute(shortcut)
        #expect(useCase.execute(shortcut).outcome == .placed(CGRect(x: 0, y: 25, width: 960, height: 1055)))
    }

    /// 사이에 창을 손으로 옮겼으면 새로 시작한 것이다 — 순환하지 않고 지금 화면에 놓는다.
    @Test
    func movingTheWindowInBetweenStartsOver() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        let shortcut = layout()
        _ = useCase.execute(shortcut)
        windows.frame = CGRect(x: 300, y: 300, width: 400, height: 400)
        #expect(useCase.execute(shortcut).outcome == .placed(CGRect(x: 0, y: 25, width: 960, height: 1055)))
    }

    @Test
    func aDifferentShortcutDoesNotCycle() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        _ = useCase.execute(layout())
        #expect(useCase.execute(layout()).outcome == .placed(CGRect(x: 0, y: 25, width: 960, height: 1055)))
    }

    /// 크기를 반올림하는 앱에서도 순환한다 — 요청한 프레임이 아니라 창이 받아들인 프레임과 비교한다.
    @Test
    func cyclingWorksForAppsThatRoundTheirSize() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        windows.constrain = { CGRect(x: $0.minX, y: $0.minY, width: $0.width - 7, height: $0.height - 11) }
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        let shortcut = layout()
        _ = useCase.execute(shortcut)
        if case .placed(let frame) = useCase.execute(shortcut).outcome {
            #expect(frame.minX == 1920)
        } else {
            Issue.record("second press did not place the window")
        }
    }

    @Test
    func noWindowIsReported() {
        let windows = FakeWindows(frame: nil)
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: cycling())
        #expect(useCase.execute(layout()).outcome == .noWindow)
    }

    /// 모든 배치는 설정 ▸ 여백을 지킨다 — 켠 부분만, 0…200 안에서.
    @Test
    func aShortcutKeepsTheMarginsThatAreSwitchedOn() {
        store.set(true, for: .edgeMarginsEnabled)
        store.set(10, for: .marginTop)
        store.set(10, for: .marginLeft)
        store.set(10, for: .marginBottom)
        store.set(10, for: .marginRight)
        store.set(40, for: .gapHorizontal)   // 사이 여백은 꺼져 있다
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: settings)
        #expect(useCase.execute(layout()).outcome == .placed(CGRect(x: 10, y: 35, width: 950, height: 1035)))
    }

    // MARK: - The panel

    @Test
    func thePanelStandsForTheWindowsScreenElseThePointers() {
        let withWindow = PlaceWindowUseCase(
            windows: FakeWindows(frame: CGRect(x: -1000, y: 300, width: 400, height: 300)), screens: screens,
            settings: settings)
        #expect(withWindow.currentContext()?.screen.id == 2)

        screens.pointer = CGPoint(x: 2400, y: 0)
        let withoutWindow = PlaceWindowUseCase(windows: FakeWindows(frame: nil), screens: screens, settings: settings)
        #expect(withoutWindow.currentContext()?.screen.id == 3)
        #expect(withoutWindow.currentContext()?.window == nil)
    }

    /// 패널은 옮길 창의 앱 이름을 알고, 그 앱의 아이콘을 보일 크기의 픽셀로 묻는다 — 이름이 없거나 창이 없으면 없다.
    @Test
    func thePanelKnowsTheWindowsAppAndAsksForItsIconAtTheSizeItIsShown() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 400, height: 300))
        let useCase = PlaceWindowUseCase(windows: windows, screens: screens, settings: settings)
        #expect(useCase.currentContext()?.appName == "Notes")
        let window = useCase.currentContext()?.window
        #expect(window.flatMap { useCase.appIcon(of: $0, side: 36) }?.width == 36)
        windows.appName = nil
        #expect(useCase.currentContext()?.appName == nil)
        windows.appName = "Notes"
        windows.frame = nil
        #expect(useCase.currentContext()?.appName == nil)
    }

    @Test
    func thePanelPlacesTheFrontWindowOnItsScreen() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = PlaceWindowUseCase(windows: windows, screens: screens, settings: settings)
        let area = GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1)
        #expect(useCase.execute(area: area, grid: GridSize(columns: 2, rows: 1), on: ScreenArrangementTests.primary).outcome
                == .placed(CGRect(x: 960, y: 25, width: 960, height: 1055)))
        #expect(windows.frame == CGRect(x: 960, y: 25, width: 960, height: 1055))
    }

    /// 놓기는 개발자 로그가 말할 것을 함께 돌려준다 — 창의 앱, 격자와 (격자가 받는 대로의) 칸, 화면의 작업 영역, 창이 있던 곳 ·
    /// 보낸 곳 · 간 곳. 창이 없으면 격자와 칸뿐이다.
    @Test
    func aPlacementTellsWhereTheWindowWasAndWhereItWasSent() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        windows.constrain = { CGRect(origin: $0.origin, size: CGSize(width: 900, height: $0.height)) }
        let panel = PlaceWindowUseCase(windows: windows, screens: screens, settings: settings)
        let right = GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1)
        let grid = GridSize(columns: 2, rows: 1)
        #expect(panel.execute(area: right, grid: grid, on: ScreenArrangementTests.primary)
                == PlacementReport(outcome: .placed(CGRect(x: 960, y: 25, width: 900, height: 1055)), grid: grid,
                                   area: right, appName: "Notes", workArea: ScreenArrangementTests.primary.workArea,
                                   from: CGRect(x: 100, y: 100, width: 500, height: 500),
                                   to: CGRect(x: 960, y: 25, width: 960, height: 1055)))

        let shortcuts = ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: settings)
        let wide = LayoutShortcut(id: UUID(), name: "Wide", grid: grid,
                                  area: GridArea(column: 1, row: 0, columnSpan: 3, rowSpan: 1), isEnabled: true, isGlobal: true)
        #expect(shortcuts.execute(wide).area == right)
        windows.frame = nil
        #expect(shortcuts.execute(wide) == PlacementReport(outcome: .noWindow, grid: grid, area: right))
        #expect(panel.execute(area: right, grid: grid, on: ScreenArrangementTests.primary)
                == PlacementReport(outcome: .noWindow, grid: grid, area: right,
                                   workArea: ScreenArrangementTests.primary.workArea))
    }

    /// 미리 보기도 놓을 자리도 같은 여백으로 — 설정이 바뀌면 다음 계산부터 따른다.
    @Test
    func thePanelsPreviewAndPlacementKeepTheSameMargins() {
        let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
        let useCase = PlaceWindowUseCase(windows: windows, screens: screens, settings: settings)
        let area = GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1)
        let grid = GridSize(columns: 2, rows: 1)
        store.set(true, for: .gapsEnabled)
        store.set(20, for: .gapHorizontal)
        let preview = useCase.frame(for: area, in: grid, on: ScreenArrangementTests.primary)
        #expect(preview == CGRect(x: 970, y: 25, width: 950, height: 1055))
        #expect(useCase.execute(area: area, grid: grid, on: ScreenArrangementTests.primary).outcome == .placed(preview))
    }
}
