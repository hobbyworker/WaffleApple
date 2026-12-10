//
//  CornerPaletteUseCase.swift
//  WaffleKit — Domain / UseCases
//
//  A window dragged to a screen corner — or the middle of the left, right or top edge — and
//  held there can be let go over one of the places that spot offers, with the margins every
//  placement keeps. Letting go at once is macOS's own tiling and none of this. The mouse is only
//  watched while Settings ▸ Corner is on.
//

import CoreGraphics

/// A spot the drag is at, its screen, and whether macOS's tiling preview is what says so.
public struct SpotFound: Hashable, Sendable {
    public let spot: ScreenSpot
    public let screen: DisplayScreen
    public let bySystem: Bool

    public init(spot: ScreenSpot, screen: DisplayScreen, bySystem: Bool) {
        self.spot = spot
        self.screen = screen
        self.bySystem = bySystem
    }
}

@MainActor
public final class CornerPaletteUseCase {
    private let windows: WindowGateway
    private let screens: ScreenGateway
    private let tiling: SystemTilingGateway
    private let mouse: MouseWatcher
    private let settings: CornerPaletteSettings
    private let grid: GridSettings
    /// The window under the pointer when the drag began, as it was then.
    private var held: TargetWindow?
    /// Where on `held` the drag began.
    private var pressedAt: CGPoint?
    /// Whether `held` was found only after the drag began, at the pointer — then the pointer may merely have passed
    /// over it, so it counts only once it has moved.
    private var heldFoundLate = false

    /// Points a window may drift without counting as moved or resized — apps round.
    public static let tolerance: CGFloat = 2
    /// How far below a window's top edge its title bar can reach — unified toolbars are
    /// the tallest.
    public static let titleBand: CGFloat = 52
    /// The strip along a window's edges that resizes it rather than moving it.
    public static let edgeBand: CGFloat = 4

    public init(windows: WindowGateway, screens: ScreenGateway, tiling: SystemTilingGateway, mouse: MouseWatcher,
                settings: CornerPaletteSettings, grid: GridSettings) {
        self.windows = windows
        self.screens = screens
        self.tiling = tiling
        self.mouse = mouse
        self.settings = settings
        self.grid = grid
    }

    // MARK: - The switch and the mouse

    /// Settings ▸ Corner's switch.
    public var isEnabled: Bool { settings.isEnabled }

    /// Calls `changed` whenever a setting may have changed — the switch among them — until the
    /// watch is cancelled.
    public func watchSettings(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        settings.watchChanges(changed)
    }

    /// The left button's presses, drag steps and releases in other apps — only watched, never
    /// taken — until `stopWatchingMouse()`.
    public func watchMouse(_ event: @escaping @MainActor (MouseButtonEvent) -> Void) {
        mouse.watch(event)
    }

    public func stopWatchingMouse() {
        mouse.stopWatching()
    }

    public func pointer() -> CGPoint {
        screens.pointerLocation()
    }

    // MARK: - The drag

    /// A drag began — pressed at `pressed`, the pointer now at `pointer`: remember the window it
    /// carries, if there is one. A window being moved follows the pointer and may have left the
    /// point pressed already — what is behind it there would be taken instead — so the pointer is
    /// asked first, then the point pressed. macOS's windows are noted now, found or not: a preview macOS shows after
    /// this is the drag's.
    @discardableResult
    public func dragBegan(pressedAt pressed: CGPoint, pointer: CGPoint) -> Bool {
        held = nil
        pressedAt = nil
        heldFoundLate = false
        for point in [pointer, pressed] {
            if let window = windows.window(at: point) {
                held = window
                pressedAt = point
                break
            }
        }
        tiling.beginWatching()
        return held != nil
    }

    /// No window was found where the drag began: look again at the pointer — a window being moved follows it, so it
    /// is there once it moves, though AX can miss it in a drag's first moment. Only the pointer: the point pressed
    /// has been left behind, and what is there now is behind the window. A drag that moves no window may cross one
    /// too, so a window found this way counts only once it has moved (`carriesHeldWindow`).
    @discardableResult
    public func findHeldWindow(at pointer: CGPoint) -> Bool {
        guard held == nil else { return true }
        guard let window = windows.window(at: pointer) else { return false }
        held = window
        pressedAt = nil
        heldFoundLate = true
        return true
    }

    public func dragEnded() {
        held = nil
        pressedAt = nil
        heldFoundLate = false
    }

    /// Whether the drag, resting at `found`, is moving the window it holds — what opens the palette there. macOS
    /// previews only a window being moved, so its preview says so for the window the drag began on; a window found
    /// later has to have moved.
    public func carriesHeldWindow(into found: SpotFound) -> Bool {
        guard held != nil else { return false }
        return (found.bySystem && !heldFoundLate) || isMovingHeldWindow(into: found.spot, of: found.screen)
    }

    /// Where the drag is, as far as the palette goes. Where macOS tiles, the spot whose tiling
    /// preview macOS is showing — so the palette never comes before macOS, nor anywhere macOS
    /// doesn't. Where macOS doesn't tile (an older macOS, or tiling switched off), the spot
    /// the pointer is up against. `bySystem` says which.
    public func spot(at pointer: CGPoint) -> SpotFound? {
        let screens = screens.screens()
        if let preview = tiling.preview(), let found = CornerPalette.spot(forPreview: preview, among: screens) {
            return SpotFound(spot: found.spot, screen: found.screen, bySystem: true)
        }
        guard let found = CornerPalette.spot(at: pointer, among: screens), !tiling.tiles(at: found.spot)
        else { return nil }
        return SpotFound(spot: found.spot, screen: found.screen, bySystem: false)
    }

    /// Whether macOS is showing its tiling preview — letting go now is macOS's to handle.
    public var systemPreviewShows: Bool { tiling.preview() != nil }

    /// Whether macOS tiles wherever the window is let go right now (⌥ held) — then no spot
    /// is the palette's.
    public var systemTilesAnywhere: Bool { tiling.tilesAnywhere() }

    /// Whether the drag is MOVING the window it began on, now that the pointer rests at
    /// `spot` of `screen`.
    ///
    /// Mostly the window is somewhere else by then. Its size may have changed on the way —
    /// macOS gives a window it tiled its old size back as soon as it is dragged away — and a
    /// resize is told apart by the edges it leaves in place, one on each axis. A window up
    /// against the menu bar can't go any higher, though: dragged by its title bar to a top
    /// spot, it may not have moved at all. A drag that selects text in the window or
    /// carries a file out of it leaves the window as it was.
    public func isMovingHeldWindow(into spot: ScreenSpot, of screen: DisplayScreen) -> Bool {
        guard let held, let now = windows.frame(of: held.handle) else { return false }
        let was = held.frame
        func same(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) <= Self.tolerance }
        let moved = !same(now.minX, was.minX) || !same(now.minY, was.minY)
        let resized = !same(now.width, was.width) || !same(now.height, was.height)
        if moved {
            let edgesKept = (same(now.minX, was.minX) || same(now.maxX, was.maxX))
                && (same(now.minY, was.minY) || same(now.maxY, was.maxY))
            return !(resized && edgesKept)
        }
        guard !resized, spot.isTop, let pressedAt, same(was.minY, screen.workArea.minY)
        else { return false }
        let depth = pressedAt.y - was.minY
        return depth > Self.edgeBand && depth <= Self.titleBand
            && pressedAt.x - was.minX > Self.edgeBand && was.maxX - pressedAt.x > Self.edgeBand
    }

    /// The window the drag began on, while the drag lasts.
    public var heldWindow: TargetWindow? { held }

    // MARK: - The places

    /// What holding at `spot` opens out, in order — nil when it opens nothing: no places, or only
    /// what macOS tiling gives there anyway.
    public func places(openingAt spot: ScreenSpot) -> [CornerPaletteItem]? {
        let items = settings.items(at: spot)
        return CornerPalette.opens(items, at: spot) ? items : nil
    }

    /// Where `item` puts a window on `screen` — for the preview, and for placing.
    public func frame(for item: CornerPaletteItem, on screen: DisplayScreen) -> CGRect {
        let area = item.area.clamped(to: item.grid) ?? item.grid.everything
        return GridGeometry.frame(for: area, in: item.grid, on: screen.workArea, margins: grid.margins)
    }

    /// Sends `window` — taken from `heldWindow` when the drag ended — to `item`.
    public func place(_ window: TargetWindow, at item: CornerPaletteItem, on screen: DisplayScreen) -> PlacementReport {
        let target = frame(for: item, on: screen)
        let result = windows.setFrame(target, of: window.handle)
        return PlacementReport(outcome: result.map(PlacementOutcome.placed) ?? .failed, grid: item.grid,
                               area: item.area.clamped(to: item.grid) ?? item.grid.everything,
                               appName: windows.appName(of: window.handle), workArea: screen.workArea,
                               from: window.frame, to: target)
    }
}
