//
//  GridPanelController.swift
//  WaffleKit — Presentation / Panel
//
//  Opens the grid panel, turns what happens in it into placements, and puts up the
//  preview while an area is being chosen. A notice waiting for the panel (`PanelNotice`) shows
//  at its foot from the opening it waited for until the panel closes or the notice is closed.
//
//  The panel takes the keyboard without activating the app, so the window in front stays
//  the one being arranged. A kept-open panel follows that window — header, and the screen
//  the panel sits on. The windows themselves — the panel, the preview, their fades, the
//  Settings window the gear opens — are the screen's (`GridPanelPresenter`).
//

import CoreGraphics
import Domain
import Foundation

/// The panel's windows as the controller drives them: AppKit's, or a stand-in in tests.
/// Frames are in the Domain's top-left global space (y down).
@MainActor
public protocol GridPanelPresenter: AnyObject {
    var isVisible: Bool { get }
    /// Shows the panel, sized to its content and centred on `area`, and gives it the
    /// keyboard — fading in unless motion is reduced.
    func present(centredOn area: CGRect)
    /// Moves the panel, already up, to centre on `area`.
    func move(centredOn area: CGRect)
    /// Hides the panel, if it is up — fading out unless motion is reduced.
    func dismiss()
    /// The panel's shadow follows what it draws, but only when told to look again.
    func redrawShadow()
    /// Grows or shrinks the panel around its content, its top edge fixed so the handle
    /// stays under the pointer.
    func fitToContent()
    /// Runs `change` — the columns and rows controls folding or unfolding — animated
    /// unless motion is reduced, and fits the panel around the result.
    func fold(_ change: () -> Void)
    /// Where the window will land.
    func showPreview(_ frame: CGRect)
    func hidePreview()
    /// Settings, brought up — what the panel's gear opens.
    func showSettings()
    /// Settings, brought up on the pane with this id — what the feature's button and a notice open.
    func showSettings(on pane: String)
}

@MainActor
public final class GridPanelController {
    /// What the panel shows.
    public let model = GridPanelModel()
    /// The panel's windows — the screen's, kept alive by the app.
    public weak var presenter: GridPanelPresenter?
    /// Where each placement is written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    private let placeWindow: PlaceWindowUseCase
    private let settings: GridSettings
    private let layouts: LayoutShortcuts
    private let runner: LayoutRunner
    private let accessibility: AccessibilityMonitor
    private let feedback: FailureFeedback
    /// Told of each window the panel places; it holds the notice that waits for the panel.
    private let notice: PanelNotice

    /// The screen the grid stands for: the screen of the window it will move.
    private var screen: DisplayScreen?
    /// An area is being dragged out on the grid right now — what Esc cancels.
    private var isChoosingArea = false
    /// Esc dropped the drag under way: the rest of it — its steps, its release — places nothing.
    private var dragIsCancelled = false
    /// Hears the app's settings while the panel is up (`show` → `dismiss`).
    private var settingsWatch: SettingsWatch?
    /// When the panel last closed because something else took the keyboard.
    private var closedByFocusLoss: Date?
    /// The header's app icon, in points — read in pixels for the panel's screen.
    private let iconSide: CGFloat
    /// The clock — the composition root's; the tests' own.
    private let now: () -> Date

    public init(placeWindow: PlaceWindowUseCase, settings: GridSettings, layouts: LayoutShortcuts,
                runner: LayoutRunner, accessibility: AccessibilityMonitor, feedback: FailureFeedback,
                notice: PanelNotice, iconSide: CGFloat, now: @escaping () -> Date) {
        self.placeWindow = placeWindow
        self.settings = settings
        self.layouts = layouts
        self.runner = runner
        self.accessibility = accessibility
        self.feedback = feedback
        self.notice = notice
        self.iconSide = iconSide
        self.now = now
    }

    public var isVisible: Bool { presenter?.isVisible ?? false }

    /// The panel shortcut and the menu-bar icon both toggle the panel.
    public func toggle() {
        if isVisible {
            dismiss()
            return
        }
        // A menu-bar click can take the keyboard first (resignKey → dismiss) and only
        // then arrive here. That click meant "close".
        if let closed = closedByFocusLoss, now().timeIntervalSince(closed) < 0.3 { return }
        show()
    }

    /// The menu's Open: brings the panel up, and leaves it be when it is up already — it opens, it
    /// never closes.
    public func open() {
        guard !isVisible else { return }
        show()
    }

    public func show() {
        accessibility.refresh()
        guard accessibility.isTrusted else {
            accessibility.presentPermissionWindow()
            return
        }
        guard let context = placeWindow.currentContext() else {
            feedback.sayNo()
            return
        }
        screen = context.screen
        model.grid = GridDimensions(settings.panelGrid)
        model.selection = nil
        isChoosingArea = false
        model.workArea = context.screen.workArea.size
        model.margins = PlacementMargins(settings.margins)
        model.gridOpacity = settings.gridOpacity
        model.backgroundOpacity = settings.backgroundOpacity
        model.showsGridControls = settings.showsGridControls
        model.gridIsFixed = settings.startsWithDefaultGrid
        model.keepsPanelOpen = settings.keepsPanelOpen
        model.showsResizePreview = settings.showsResizePreview
        // A notice that waited for the panel is this opening's — set before the panel is sized.
        if notice.take() { model.showsNotice = true }
        describeTarget(context)
        followFrontWindowWhileKeptOpen()
        watchSettings()
        presenter?.present(centredOn: context.screen.workArea)
    }

    /// The front window became another one while the panel stayed open. The header
    /// follows it, and a window on another screen brings the panel there so the grid
    /// still stands for the screen it will move on. Never mid-drag — the panel must
    /// not slide out from under the pointer.
    private func followFrontWindow() {
        guard settings.keepsPanelOpen, isVisible, !isChoosingArea,
              let context = placeWindow.currentContext()
        else { return }
        describeTarget(context)
        // An app with no window open leaves nothing to stand for: the panel stays.
        guard context.window != nil, context.screen.id != screen?.id else { return }
        screen = context.screen
        model.workArea = context.screen.workArea.size
        presenter?.move(centredOn: context.screen.workArea)
    }

    /// A setting the panel shows moved while it is up, so the panel takes it at once —
    /// whether it moved in Settings or in the panel's own controls.
    ///
    /// Only changed values are written through: the settings are written for all sorts
    /// of reasons and every assignment redraws the panel. The grid size is left out on
    /// purpose — changing it would drop the area being chosen under the pointer.
    private func settingsChanged() {
        guard isVisible else { return }
        let margins = PlacementMargins(settings.margins)
        if margins != model.margins { model.margins = margins }
        let gridOpacity = settings.gridOpacity
        if gridOpacity != model.gridOpacity { model.gridOpacity = gridOpacity }
        let backgroundOpacity = settings.backgroundOpacity
        if backgroundOpacity != model.backgroundOpacity {
            model.backgroundOpacity = backgroundOpacity
            presenter?.redrawShadow()
        }
        if model.showsResizePreview != settings.showsResizePreview {
            model.showsResizePreview = settings.showsResizePreview
            // Switched off mid-drag, the preview already on screen has to go.
            if !model.showsResizePreview { presenter?.hidePreview() }
        }
        if model.keepsPanelOpen != settings.keepsPanelOpen {
            model.keepsPanelOpen = settings.keepsPanelOpen
            followFrontWindowWhileKeptOpen()
        }
        // The warning appears and disappears under the sliders, so the panel has to
        // grow and shrink around it.
        if model.gridIsFixed != settings.startsWithDefaultGrid {
            model.gridIsFixed = settings.startsWithDefaultGrid
            if model.showsGridControls { presenter?.fitToContent() }
        }
    }

    /// Watching the front window is what "keep the panel open" buys; the watcher starts
    /// and stops with the switch so turning it on mid-session works like reopening.
    private func followFrontWindowWhileKeptOpen() {
        if model.keepsPanelOpen {
            placeWindow.watchFrontWindow { [weak self] in self?.followFrontWindow() }
        } else {
            placeWindow.stopWatchingFrontWindow()
        }
    }

    /// Every write to the settings is announced at once, a slider being dragged included.
    /// **Never write from the answer** — it would come back as another change.
    private func watchSettings() {
        guard settingsWatch == nil else { return }
        settingsWatch = settings.watchChanges { [weak self] in self?.settingsChanged() }
    }

    private func stopWatchingSettings() {
        settingsWatch?.cancel()
        settingsWatch = nil
    }

    /// Closes the panel, and with it the notice it shows: that one is over.
    public func dismiss() {
        presenter?.hidePreview()
        placeWindow.stopWatchingFrontWindow()
        stopWatchingSettings()
        presenter?.dismiss()
        model.showsNotice = false
    }

    /// The notice's own close: it is over, and the panel stays — fitted around what is left.
    public func closeNotice() {
        guard model.showsNotice else { return }
        model.showsNotice = false
        presenter?.fitToContent()
    }

    // MARK: - Panel events

    /// A press on the grid starts a drag — one Esc may drop.
    public func dragStarted() {
        dragIsCancelled = false
    }

    public func selectionChanged(_ area: CellArea?) {
        guard !dragIsCancelled else {
            model.selection = nil
            return
        }
        isChoosingArea = area != nil
        guard settings.showsResizePreview, let area, let screen else {
            presenter?.hidePreview()
            return
        }
        presenter?.showPreview(placeWindow.frame(for: area.area, in: model.grid.size, on: screen))
    }

    /// The drag let go on `area` — the window goes there, unless Esc dropped this drag.
    public func commit(_ area: CellArea) {
        guard !dragIsCancelled else {
            dragIsCancelled = false
            model.selection = nil
            return
        }
        isChoosingArea = false
        presenter?.hidePreview()
        guard let screen else { return }
        let report = placeWindow.execute(area: area.area, grid: model.grid.size, on: screen)
        developerLog? { [.placement(.gridPanel, report)] }
        switch report.outcome {
        case .placed: notice.placed()
        case .noWindow, .failed: feedback.sayNo()
        }
        finishAction()
    }

    public func gridChanged(_ grid: GridDimensions) {
        model.grid = grid
        model.selection = nil
        isChoosingArea = false
        settings.lastGrid = grid.size
        presenter?.hidePreview()
    }

    /// The gear: Settings comes up, and the panel closes unless it is kept open.
    public func openSettings() {
        if !settings.keepsPanelOpen {
            dismiss()
        }
        presenter?.showSettings()
    }

    /// A pane asked for from the panel — the button beside the gear, a notice's action: as the gear
    /// does — Settings comes up, on that pane, and the panel closes unless it is kept open.
    public func openPane(_ pane: String) {
        if !settings.keepsPanelOpen {
            dismiss()
        }
        presenter?.showSettings(on: pane)
    }

    /// macOS's key code for Esc (`kVK_Escape`).
    private static let escapeKeyCode = 53

    /// A key pressed in the open panel; true when it was one of the panel's. Esc first — mid-drag
    /// it drops the area being chosen and leaves the panel open, any other time it closes the
    /// panel. Then a panel-only layout shortcut, which places the window.
    public func keyPressed(keyCode: Int, modifierFlags: UInt) -> Bool {
        if keyCode == Self.escapeKeyCode {
            isChoosingArea ? cancelChoosing() : dismiss()
            return true
        }
        guard let layout = layouts.panelLayout(matching: KeyPress(keyCode: keyCode, modifierFlags: modifierFlags))
        else { return false }
        runner.run(layout)
        finishAction()
        return true
    }

    /// Drops the area being dragged out. The rest of that drag is ignored, so letting go of the
    /// mouse places nothing.
    private func cancelChoosing() {
        isChoosingArea = false
        dragIsCancelled = true
        model.selection = nil
        presenter?.hidePreview()
    }

    /// Folds the columns/rows controls, remembers the state, and resizes the panel
    /// with the top edge fixed so the handle stays under the pointer.
    public func toggleGridControls() {
        let shows = !model.showsGridControls
        settings.showsGridControls = shows
        if let presenter {
            presenter.fold { model.showsGridControls = shows }
        } else {
            model.showsGridControls = shows
        }
    }

    /// The panel's own copies of the two Settings ▸ Grid switches. Writing the setting
    /// is enough — `settingsChanged` hears it and moves the model, here and in Settings.
    public func setKeepsPanelOpen(_ on: Bool) {
        settings.keepsPanelOpen = on
    }

    public func setShowsResizePreview(_ on: Bool) {
        settings.showsResizePreview = on
    }

    /// Losing the keyboard means the user moved on, unless the panel is kept open.
    public func lostKeyboard() {
        guard !settings.keepsPanelOpen else { return }
        closedByFocusLoss = now()
        dismiss()
    }

    /// After a placement: stay for the next window, or get out of the way.
    private func finishAction() {
        if settings.keepsPanelOpen {
            model.selection = nil
            describeTarget(placeWindow.currentContext())
        } else {
            dismiss()
        }
    }

    /// The window the panel will move: its app's name, and its icon drawn for the panel's screen.
    private func describeTarget(_ context: PlaceWindowUseCase.Context?) {
        guard let context, let window = context.window else {
            model.targetName = nil
            model.targetIcon = nil
            return
        }
        model.targetName = context.appName
        let side = Int((iconSide * context.screen.scale).rounded())
        model.targetIcon = placeWindow.appIcon(of: window, side: side).map(AppIconImage.init)
    }
}
