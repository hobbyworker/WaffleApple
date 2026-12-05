//
//  Placement.swift
//  WaffleKit — Domain / UseCases
//
//  Sending a window to an area of the grid. The grid stands for one screen; an area picked on it —
//  in the panel, by a layout shortcut — sends the front window there, keeping the margins every
//  placement keeps.
//

import CoreGraphics
import Foundation

/// What became of a placement — the grid panel's, a layout shortcut's or Corner's.
public enum PlacementOutcome: Equatable, Sendable {
    /// The window took this frame — apps may constrain their size.
    case placed(CGRect)
    /// There was no window to move.
    case noWindow
    /// The window wouldn't move.
    case failed
}

/// A placement as it went — what became of it, and what it was asked and found, which the developer log tells.
public struct PlacementReport: Equatable, Sendable {
    public let outcome: PlacementOutcome
    /// The grid, and the area on it as the grid takes it.
    public let grid: GridSize
    public let area: GridArea
    /// The window's app, as the app names itself — nil with no window, or an app that gives no name.
    public let appName: String?
    /// The work area of the screen the area stands on — nil when no screen was found.
    public let workArea: CGRect?
    /// Where the window was — nil with no window.
    public let from: CGRect?
    /// Where it was sent — nil when it wasn't. Where it ended up is the outcome's.
    public let to: CGRect?

    public init(outcome: PlacementOutcome, grid: GridSize, area: GridArea, appName: String? = nil,
                workArea: CGRect? = nil, from: CGRect? = nil, to: CGRect? = nil) {
        self.outcome = outcome
        self.grid = grid
        self.area = area
        self.appName = appName
        self.workArea = workArea
        self.from = from
        self.to = to
    }
}

@MainActor
public final class PlaceWindowUseCase {
    /// The screen the panel stands for, the window it would move, and that window's app.
    public struct Context: Equatable, Sendable {
        public let screen: DisplayScreen
        public let window: TargetWindow?
        /// The name of the window's app, as the app gives it.
        public let appName: String?

        public init(screen: DisplayScreen, window: TargetWindow?, appName: String?) {
            self.screen = screen
            self.window = window
            self.appName = appName
        }
    }

    private let windows: WindowGateway
    private let screens: ScreenGateway
    private let settings: GridSettings

    public init(windows: WindowGateway, screens: ScreenGateway, settings: GridSettings) {
        self.windows = windows
        self.screens = screens
        self.settings = settings
    }

    /// The front window and its screen — or, with no window, the screen under the pointer.
    public func currentContext() -> Context? {
        let all = screens.screens()
        let window = windows.frontmostWindow()
        let screen = window.flatMap { ScreenArrangement.screen(containing: $0.frame, among: all) }
            ?? ScreenArrangement.screen(containing: screens.pointerLocation(), among: all)
        return screen.map { Context(screen: $0, window: window, appName: window.flatMap { windows.appName(of: $0.handle) }) }
    }

    /// The icon of the window's app, `side` pixels square — for the panel's header, at the size it shows it.
    public func appIcon(of window: TargetWindow, side: Int) -> AppIcon? {
        windows.appIcon(of: window.handle, side: side)
    }

    /// A panel kept open follows the user; read `currentContext()` again for the new window.
    public func watchFrontWindow(_ changed: @escaping @MainActor () -> Void) {
        windows.watchFrontWindow(changed)
    }

    public func stopWatchingFrontWindow() {
        windows.stopWatchingFrontWindow()
    }

    /// Where `area` would put a window — for the preview while choosing.
    public func frame(for area: GridArea, in grid: GridSize, on screen: DisplayScreen) -> CGRect {
        GridGeometry.frame(for: area, in: grid, on: screen.workArea, margins: settings.margins)
    }

    /// Sends the front window — whichever it is NOW, not when the panel opened — to `area`.
    public func execute(area: GridArea, grid: GridSize, on screen: DisplayScreen) -> PlacementReport {
        guard let window = windows.frontmostWindow() else {
            return PlacementReport(outcome: .noWindow, grid: grid, area: area, workArea: screen.workArea)
        }
        let target = frame(for: area, in: grid, on: screen)
        let result = windows.setFrame(target, of: window.handle)
        return PlacementReport(outcome: result.map(PlacementOutcome.placed) ?? .failed, grid: grid, area: area,
                               appName: windows.appName(of: window.handle), workArea: screen.workArea,
                               from: window.frame, to: target)
    }
}

/// A layout shortcut sends the front window to its area; with cycling, pressing it again
/// moves it to the next screen — same shortcut, same window, still where it was left.
@MainActor
public final class ApplyLayoutShortcutUseCase {
    private struct Placement {
        let shortcutID: UUID
        let window: WindowHandle
        let screenID: UInt32
        /// The frame the window TOOK, not the one asked for — apps that round their size
        /// would never match on the next press and cycling would stall.
        let frame: CGRect
    }

    private let windows: WindowGateway
    private let screens: ScreenGateway
    private let settings: GridSettings
    private var last: Placement?

    public static let tolerance: CGFloat = 2

    public init(windows: WindowGateway, screens: ScreenGateway, settings: GridSettings) {
        self.windows = windows
        self.screens = screens
        self.settings = settings
    }

    /// Sends the front window to `shortcut`'s area, with the margins every placement keeps — or, with
    /// cycling on and the same window still where this left it, to the same area on the next screen.
    public func execute(_ shortcut: LayoutShortcut) -> PlacementReport {
        let margins = settings.margins, cyclesScreens = settings.cyclesScreens
        let area = shortcut.area.clamped(to: shortcut.grid) ?? shortcut.grid.everything
        guard let window = windows.frontmostWindow() else {
            last = nil
            return PlacementReport(outcome: .noWindow, grid: shortcut.grid, area: area)
        }
        let appName = windows.appName(of: window.handle)
        let all = screens.screens()
        guard var screen = ScreenArrangement.screen(containing: window.frame, among: all) else {
            return PlacementReport(outcome: .failed, grid: shortcut.grid, area: area, appName: appName,
                                   from: window.frame)
        }

        if cyclesScreens, let last, last.shortcutID == shortcut.id, last.window == window.handle,
           Self.isClose(window.frame, last.frame),
           let next = ScreenArrangement.screen(after: last.screenID, among: all) {
            screen = next
        }

        let target = GridGeometry.frame(for: area, in: shortcut.grid, on: screen.workArea,
                                        margins: margins)
        let report = { (outcome: PlacementOutcome) in
            PlacementReport(outcome: outcome, grid: shortcut.grid, area: area, appName: appName,
                            workArea: screen.workArea, from: window.frame, to: target)
        }
        guard let result = windows.setFrame(target, of: window.handle) else {
            last = nil
            return report(.failed)
        }
        last = Placement(shortcutID: shortcut.id, window: window.handle, screenID: screen.id, frame: result)
        return report(.placed(result))
    }

    public static func isClose(_ a: CGRect, _ b: CGRect) -> Bool {
        abs(a.minX - b.minX) <= tolerance && abs(a.minY - b.minY) <= tolerance
            && abs(a.width - b.width) <= tolerance && abs(a.height - b.height) <= tolerance
    }
}
