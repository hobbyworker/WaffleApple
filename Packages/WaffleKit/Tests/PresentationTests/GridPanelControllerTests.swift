import CoreGraphics
import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 격자 패널 — 여는 순간 설정을 받고, 열려 있는 동안 설정을 따라가며, 놓은 뒤에는 닫히거나(기본) 다음 창을
/// 기다린다. 창은 가짜(`Windows`)가 대신한다: 위-왼쪽 좌표의 프레임을 받는다.
@MainActor
struct GridPanelControllerTests {
    final class Windows: GridPanelPresenter {
        var isVisible = false
        var presented: [CGRect] = []
        var previews: [CGRect] = []
        var dismissals = 0
        var settingsShown = 0
        var fits = 0
        func present(centredOn area: CGRect) { isVisible = true; presented.append(area) }
        func move(centredOn area: CGRect) { presented.append(area) }
        func dismiss() { isVisible = false; dismissals += 1 }
        func redrawShadow() {}
        func fitToContent() { fits += 1 }
        func fold(_ change: () -> Void) { change() }
        func showPreview(_ frame: CGRect) { previews.append(frame) }
        func hidePreview() {}
        func showSettings() { settingsShown += 1 }
        var panesShown: [String] = []
        func showSettings(on pane: String) { panesShown.append(pane) }
    }

    /// The panel's clock, moved by the tests.
    final class Clock {
        var now = Date(timeIntervalSince1970: 0)
    }

    /// What the app holds for as long as it runs — the hotkeys hold their coordinator only weakly.
    final class Held {
        var hotkeys: HotkeyCoordinator?
    }

    final class Beeps: FailureFeedback {
        var count = 0
        func sayNo() { count += 1 }
    }

    /// What hears of each window placed from outside the repository — counted, with the answer a test sets.
    final class Notices: PanelNoticeSource {
        var placements = 0
        /// Whether a window placed brings the panel a notice.
        var brings = false
        /// Whether a notice still waiting is wanted when the panel opens.
        var wanted = true
        func placed() -> Bool {
            placements += 1
            return brings
        }
        func stillWanted() -> Bool { wanted }
    }

    private let store = FakeSettings()
    private let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
    private let presenter = Windows()
    private let beeps = Beeps()
    private let permission = FakePermission()
    private let clock = Clock()
    private let notices = Notices()
    private let hotkeys = FakeHotkeys()
    private let held = Held()

    /// `layouts`: the layout shortcuts there are — their global hotkeys are installed, as the app does.
    private func makePanel(on screen: DisplayScreen = SampleScreens.primary,
                           layouts: [LayoutShortcut] = []) -> GridPanelController {
        permission.trusted = true
        let settings = GridSettings(store: store)
        let screens = FakeScreens(screen)
        let accessibility = AccessibilityMonitor(access: AccessibilityAccess(permission: permission), ticks: { _, _ in {} })
        let shortcuts = LayoutShortcuts(repository: FakeLayouts(layouts), hotkeys: hotkeys, settings: settings,
                                        newID: UUID.init)
        let notice = PanelNotice(source: notices)
        let runner = LayoutRunner(applyLayout: ApplyLayoutShortcutUseCase(windows: windows, screens: screens,
                                                                          settings: settings),
                                  accessibility: accessibility, feedback: beeps, placements: notice)
        let panel = GridPanelController(placeWindow: PlaceWindowUseCase(windows: windows, screens: screens,
                                                                        settings: settings),
                                        settings: settings, layouts: shortcuts, runner: runner,
                                        accessibility: accessibility, feedback: beeps, notice: notice, iconSide: 18,
                                        now: { [clock] in clock.now })
        panel.presenter = presenter
        let coordinator = HotkeyCoordinator(panel: panel, runner: runner,
                                            hotkeys: GlobalHotkeys(hotkeys: hotkeys, layouts: shortcuts))
        coordinator.install()
        held.hotkeys = coordinator
        return panel
    }

    /// 메뉴 막대를 누르면 그 클릭이 키보드를 먼저 가져가 패널이 닫히고, 그다음에 열기·닫기가 온다 — 그 클릭은 "닫기"였다.
    /// 조금 지난 뒤의 클릭은 다시 연다. (열어 두는 패널은 키보드를 잃어도 닫히지 않는다.)
    @Test
    func aClickThatTookTheKeyboardFirstMeantClose() {
        store.set(false, for: .keepsPanelOpen)
        let panel = makePanel()
        panel.show()
        panel.lostKeyboard()
        #expect(!panel.isVisible)
        clock.now += 0.1
        panel.toggle()
        #expect(!panel.isVisible)
        clock.now += 0.5
        panel.toggle()
        #expect(panel.isVisible)
    }

    /// 패널의 Esc 는 패널이 가린다 — 영역을 고르는 중이면 그것만 버리고 패널은 남고, 아니면 패널을 닫는다. 다른 키는 패널 전용
    /// 배치가 아니면 패널의 것이 아니다.
    @Test
    func escDropsTheAreaBeingChosenFirstThenClosesThePanel() {
        let panel = makePanel()
        panel.show()
        panel.selectionChanged(CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1))
        #expect(panel.keyPressed(keyCode: 53, modifierFlags: 0))
        #expect(panel.isVisible && panel.model.selection == nil)
        #expect(panel.keyPressed(keyCode: 53, modifierFlags: 0))
        #expect(!panel.isVisible && presenter.dismissals == 1)
        #expect(!panel.keyPressed(keyCode: 0, modifierFlags: 0))
    }

    /// Esc 로 버린 끌기는 그 뒤의 걸음도, 놓기도 창을 놓지 않는다 — 다음 끌기는 다시 놓는다.
    @Test
    func aDragEscDroppedPlacesNothingAndTheNextOneDoes() {
        let panel = makePanel()
        panel.show()
        panel.dragStarted()
        panel.selectionChanged(CellArea(column: 0, row: 0, columnSpan: 2, rowSpan: 1))
        #expect(panel.keyPressed(keyCode: 53, modifierFlags: 0))
        panel.model.selection = CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 2)   // 화면이 다음 걸음에서 쓴 것
        panel.selectionChanged(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 2))
        #expect(panel.model.selection == nil)
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 2))
        #expect(windows.frame == CGRect(x: 100, y: 100, width: 500, height: 500))
        #expect(panel.isVisible && panel.model.selection == nil)

        panel.dragStarted()
        panel.commit(CellArea(column: 4, row: 2, columnSpan: 1, rowSpan: 1))
        #expect(windows.frame != CGRect(x: 100, y: 100, width: 500, height: 500))
    }

    /// 톱니는 설정 창을 띄우고, 열어 두지 않은 패널은 닫는다 — 열어 두면 그대로다.
    @Test
    func theGearOpensSettingsAndClosesThePanelUnlessKeptOpen() {
        store.set(false, for: .keepsPanelOpen)
        let panel = makePanel()
        panel.show()
        panel.openSettings()
        #expect(presenter.settingsShown == 1 && !panel.isVisible)

        store.set(true, for: .keepsPanelOpen)
        panel.show()
        panel.openSettings()
        #expect(presenter.settingsShown == 2 && panel.isVisible)
    }

    /// 메뉴의 "열기"는 열기만 한다 — 이미 열려 있으면 그대로 두고, 닫지 않는다.
    @Test
    func theMenusOpenOpensAndNeverCloses() {
        let panel = makePanel()
        panel.open()
        #expect(panel.isVisible && presenter.presented.count == 1)
        panel.open()
        #expect(panel.isVisible && presenter.presented.count == 1 && presenter.dismissals == 0)
    }

    /// 열면 설정을 받아 그 화면의 작업 영역 가운데에 선다 — 위-왼쪽 좌표 그대로.
    @Test
    func openingTakesTheSettingsAndStandsOnTheWindowsScreen() {
        store.set(8, for: .lastColumns)
        store.set(3, for: .lastRows)
        store.set(true, for: .edgeMarginsEnabled)
        store.set(0.1, for: .gridOpacity)
        let panel = makePanel()
        panel.show()
        #expect(presenter.presented == [SampleScreens.primary.workArea])
        #expect(panel.model.grid == GridDimensions(columns: 8, rows: 3))
        #expect(panel.model.margins.top == 10)
        #expect(panel.model.gridOpacity == 0.3)
        #expect(panel.model.targetName == "Notes")
        #expect(panel.model.targetIcon?.width == 18)
    }

    /// 머리의 앱 아이콘은 패널이 선 화면의 픽셀로 — Retina 화면에서는 두 배로 읽는다.
    @Test
    func theAppsIconIsReadInTheScreensPixels() {
        let retina = DisplayScreen(id: 9, frame: SampleScreens.primary.frame, workArea: SampleScreens.primary.workArea,
                                   scale: 2)
        let panel = makePanel(on: retina)
        panel.show()
        #expect(panel.model.targetIcon?.width == 36)
        windows.frame = nil
        panel.dismiss()
        panel.show()
        #expect(panel.model.targetIcon == nil)
        #expect(panel.model.targetName == nil)
    }

    /// 권한이 없으면 열지 않고 권한 창을 부른다.
    @Test
    func withoutThePermissionNothingOpens() {
        let panel = makePanel()
        permission.trusted = false
        panel.show()
        #expect(presenter.presented.isEmpty)
    }

    /// 영역을 고르면 그 자리를 미리 보이고, 놓으면 옮긴다. 열어 두기를 끄면 놓은 뒤 닫힌다.
    @Test
    func choosingPreviewsAndCommittingPlaces() {
        store.set(false, for: .keepsPanelOpen)
        let panel = makePanel()
        panel.show()
        let left = CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6)
        panel.selectionChanged(left)
        #expect(presenter.previews == [CGRect(x: 0, y: 25, width: 960, height: 1055)])
        panel.commit(left)
        #expect(windows.frame == CGRect(x: 0, y: 25, width: 960, height: 1055))
        #expect(presenter.dismissals == 1)
        #expect(beeps.count == 0)
    }

    /// 놓은 것은 개발자 로그에 — 어디서, 무엇을.
    @Test
    func aPlacementIsWrittenToTheDeveloperLog() {
        let panel = makePanel()
        var written: [DeveloperLogLine] = []
        panel.developerLog = { written += $0() }
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        windows.frame = nil
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1))
        guard written.count == 2, case .placed(.gridPanel, let facts) = written[0] else {
            Issue.record("\(written)")
            return
        }
        #expect(facts.app == "Notes" && facts.took == "0,25 960×1055")
        #expect(written[1] == .noWindow(.gridPanel))
    }

    /// 옮길 창이 없으면 아니라고 말한다.
    @Test
    func nothingToPlaceSaysNo() {
        let panel = makePanel()
        panel.show()
        windows.frame = nil
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1))
        #expect(beeps.count == 1)
    }

    /// 열려 있는 동안 바뀐 설정은 곧바로 패널에 — 격자 크기는 빼고(고르던 영역이 날아간다).
    @Test
    func whileOpenTheSettingsAreFollowed() {
        let panel = makePanel()
        panel.show()
        let grid = panel.model.grid
        let settings = GridSettings(store: store)
        settings.backgroundOpacity = 0.5
        settings.columns = 2
        settings.keepsPanelOpen = false
        #expect(panel.model.backgroundOpacity == 0.5)
        #expect(!panel.model.keepsPanelOpen)
        #expect(panel.model.grid == grid)
        panel.dismiss()
        settings.backgroundOpacity = 0.9
        #expect(panel.model.backgroundOpacity == 0.5)   // 닫힌 뒤에는 듣지 않는다
        #expect(store.watcherCount == 0)
    }

    /// 패널의 격자와 접힌 조절기는 다음에도 그대로 — 설정에 남는다.
    @Test
    func thePanelsOwnGridAndControlsAreKept() {
        let panel = makePanel()
        panel.show()
        panel.gridChanged(GridDimensions(columns: 4, rows: 2))
        #expect(GridSettings(store: store).lastGrid == GridSize(columns: 4, rows: 2))
        panel.toggleGridControls()
        #expect(store.bools[.showsGridControls] == true)
        #expect(panel.model.showsGridControls)
        panel.setShowsResizePreview(false)
        #expect(!panel.model.showsResizePreview)
    }

    /// 모델은 설정의 처음 값에서 시작한다 — 패널과 설정 창이 같은 값을 본다. 접혀 있는 것이 처음이다.
    @Test
    func theModelStartsFromTheDefaults() {
        let model = GridPanelModel()
        #expect(model.showsGridControls == false && GridSettings.Default.showsGridControls == false)
        #expect(model.keepsPanelOpen == GridSettings.Default.keepsPanelOpen)
        #expect(model.showsResizePreview == GridSettings.Default.showsResizePreview)
        #expect(model.grid == GridDimensions(columns: GridSettings.Default.columns, rows: GridSettings.Default.rows))
    }

    // MARK: - 창을 놓았다는 것 · 패널의 알림

    /// 패널이 창을 놓을 때마다 그 일이 전해진다(밖에서 온 것이 듣는다). 움직이지 않은 창은 전하지 않는다.
    @Test
    func aWindowPlacedIsToldAndOneThatWontMoveIsNot() {
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        #expect(notices.placements == 1)
        windows.frame = nil
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1))
        #expect(notices.placements == 1 && beeps.count == 1)
    }

    /// 배치 단축키가 창을 놓아도 전해진다 — 패널이 닫혀 있어도.
    @Test
    func aLayoutShortcutThatPlacesIsTold() {
        let layout = LayoutShortcut(id: UUID(), name: "왼쪽 절반", grid: GridSize(columns: 2, rows: 1),
                                    area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1),
                                    isEnabled: true, isGlobal: true)
        _ = makePanel(layouts: [layout])
        hotkeys.press(.layout(layout.id))
        #expect(windows.frame == CGRect(x: 0, y: 25, width: 960, height: 1055))
        #expect(notices.placements == 1)
    }

    /// 놓은 일이 알림을 가져오면 그 알림은 다음에 여는 패널을 기다린다 — 열려 있는 패널에는 붙지 않고, 닫았다 열면 아래에 붙는다.
    @Test
    func aNoticeWaitsForThePanelsNextOpening() {
        store.set(true, for: .keepsPanelOpen)
        notices.brings = true
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        #expect(panel.isVisible && !panel.model.showsNotice)
        panel.dismiss()
        notices.brings = false
        panel.show()
        #expect(panel.model.showsNotice)
    }

    /// 패널이 닫히면 그 알림은 끝난다 — 다시 열어도 붙지 않는다.
    @Test
    func theNoticeIsOverWhenThePanelCloses() {
        store.set(false, for: .keepsPanelOpen)
        notices.brings = true
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))   // 열어 두지 않은 패널은 놓은 뒤 닫힌다
        notices.brings = false
        panel.show()
        #expect(panel.model.showsNotice)
        panel.dismiss()
        #expect(!panel.model.showsNotice)
        clock.now += 1
        panel.toggle()
        #expect(panel.isVisible && !panel.model.showsNotice)
    }

    /// 알림의 닫기는 알림만 내린다 — 패널은 남고 남은 것에 맞춰 줄어든다. 다시 열어도 붙지 않는다.
    @Test
    func closingTheNoticeLeavesThePanelOpen() {
        notices.brings = true
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        panel.dismiss()
        notices.brings = false
        panel.show()
        panel.closeNotice()
        #expect(panel.isVisible && !panel.model.showsNotice && presenter.fits == 1)
        panel.closeNotice()
        #expect(presenter.fits == 1)
        panel.dismiss()
        panel.show()
        #expect(!panel.model.showsNotice)
    }

    /// 기다리던 알림이 패널이 열릴 때 더는 원하지 않는 것이면(그사이 스위치를 껐다) 붙지 않고 버려진다 — 다시 켜도 돌아오지 않는다.
    @Test
    func aNoticeNoLongerWantedIsDroppedWhenThePanelOpens() {
        notices.brings = true
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        panel.dismiss()
        notices.brings = false
        notices.wanted = false
        panel.show()
        #expect(panel.isVisible && !panel.model.showsNotice)
        notices.wanted = true
        panel.dismiss()
        clock.now += 1
        panel.show()
        #expect(!panel.model.showsNotice)
    }

    /// 패널에서 설정 창의 탭을 부르면(톱니 옆의 단추 · 알림의 단추) 톱니와 같다 — 설정 창이 그 탭으로 뜨고, 열어 두지 않은 패널은
    /// 닫히고, 열어 둔 패널은 그대로다.
    @Test
    func aPaneAskedForDoesAsTheGearDoes() {
        store.set(false, for: .keepsPanelOpen)
        let panel = makePanel()
        panel.show()
        panel.openPane("extra")
        #expect(presenter.panesShown == ["extra"] && !panel.isVisible)

        store.set(true, for: .keepsPanelOpen)
        panel.show()
        panel.openPane("extra")
        #expect(presenter.panesShown == ["extra", "extra"] && panel.isVisible)
        #expect(presenter.settingsShown == 0)
    }

    /// 아무것도 알림을 가져오지 않았으면 패널에 알림이 없다.
    @Test
    func withNothingBroughtThePanelShowsNoNotice() {
        let panel = makePanel()
        panel.show()
        panel.commit(CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6))
        panel.dismiss()
        panel.show()
        #expect(notices.placements == 1 && !panel.model.showsNotice)
    }
}
