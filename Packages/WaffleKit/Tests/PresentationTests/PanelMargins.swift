import CoreGraphics
import Domain
import Foundation
import PortFakes
import Presentation

/// The margins a grid picture is drawn with, as the panel takes them from Settings ▸ Margins — the one
/// way the presentation hands any out. Every edge `edges`, both gaps `gaps`, both switched on.
@MainActor
func panelMargins(edges: Int, gaps: Int) -> PlacementMargins {
    final class Silent: FailureFeedback, PanelNoticeSource {
        func sayNo() {}
        func placed() -> Bool { false }
        func stillWanted() -> Bool { false }
    }
    let store = FakeSettings()
    store.set(true, for: .edgeMarginsEnabled)
    store.set(true, for: .gapsEnabled)
    for edge in [Setting.marginTop, .marginLeft, .marginBottom, .marginRight] { store.set(edges, for: edge) }
    store.set(gaps, for: .gapHorizontal)
    store.set(gaps, for: .gapVertical)
    let settings = GridSettings(store: store)
    let windows = FakeWindows(frame: CGRect(x: 100, y: 100, width: 500, height: 500))
    let screens = FakeScreens(SampleScreens.primary)
    let permission = FakePermission()
    permission.trusted = true
    let accessibility = AccessibilityMonitor(access: AccessibilityAccess(permission: permission), ticks: { _, _ in {} })
    let feedback = Silent()
    let notice = PanelNotice(source: feedback)
    let shortcuts = LayoutShortcuts(repository: FakeLayouts(), hotkeys: FakeHotkeys(), settings: settings,
                                    newID: UUID.init)
    let runner = LayoutRunner(applyLayout: ApplyLayoutShortcutUseCase(windows: windows, screens: screens, settings: settings),
                              accessibility: accessibility, feedback: feedback, placements: notice)
    let panel = GridPanelController(placeWindow: PlaceWindowUseCase(windows: windows, screens: screens, settings: settings),
                                    settings: settings, layouts: shortcuts, runner: runner, accessibility: accessibility,
                                    feedback: feedback, notice: notice, iconSide: 18, now: { Date(timeIntervalSince1970: 0) })
    panel.show()
    return panel.model.margins
}
