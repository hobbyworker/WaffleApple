//
//  Gateways.swift
//  WaffleKit — Domain / Repositories
//
//  What the use cases need from the outside world, as protocols; DataLayer implements them.
//  Only the use cases call them — Presentation goes through a use case.
//

import CoreGraphics

@MainActor
public protocol WindowGateway: AnyObject {
    /// The focused window of the frontmost app that isn't Waffle, if it can be read.
    func frontmostWindow() -> TargetWindow?

    /// Another app's window under `point` — the one a drag starting there would move.
    /// Its handle stays good while the front window is read in between.
    func window(at point: CGPoint) -> TargetWindow?

    /// Where the window is now.
    func frame(of window: WindowHandle) -> CGRect?

    /// `frame` is top-left global space. Returns the frame the window actually took —
    /// apps may constrain their size — or nil if it couldn't be moved at all.
    func setFrame(_ frame: CGRect, of window: WindowHandle) -> CGRect?

    /// The name of the app the window belongs to, as that app gives it — nil when it gives none.
    func appName(of window: WindowHandle) -> String?

    /// The icon of the app the window belongs to, `side` pixels square — nil when it has none.
    func appIcon(of window: WindowHandle, side: Int) -> AppIcon?

    /// Calls `changed` whenever the front window may have become another one, until
    /// `stopWatchingFrontWindow()`. Waffle's own windows don't count; one watcher at a time.
    func watchFrontWindow(_ changed: @escaping @MainActor () -> Void)
    func stopWatchingFrontWindow()
}

/// The displays, and the pointer among them — top-left global space.
@MainActor
public protocol ScreenGateway: AnyObject {
    func screens() -> [DisplayScreen]
    func pointerLocation() -> CGPoint
}

/// macOS's own window tiling — what the corner palette follows rather than guesses at.
@MainActor
public protocol SystemTilingGateway: AnyObject {
    /// Whether macOS tiles a window let go at `spot`, on this macOS with its settings.
    func tiles(at spot: ScreenSpot) -> Bool
    /// Whether macOS tiles a window wherever it is let go right now — it does while ⌥ is held.
    func tilesAnywhere() -> Bool
    /// Notes the windows already up, so that a preview is one that comes up afterwards.
    func beginWatching()
    /// Where macOS's tiling preview is, if one has come up since `beginWatching()` — top-left
    /// global space.
    func preview() -> CGRect?
}

@MainActor
public protocol LayoutShortcutRepository: AnyObject {
    /// The kept layouts; nothing kept is none. A layout that can't be read is left out, and so is all of it when the list
    /// itself can't be — `hasUnreadable` says so.
    func load() -> KeptList<LayoutShortcut>
    func save(_ layouts: [LayoutShortcut])
    /// Keeps what is kept now, as it is, under a name of its own on this Mac — so that a save doesn't replace what couldn't
    /// be read. Once for the same value.
    func keepAside()
}

@MainActor
public protocol AccessibilityPermissionGateway: AnyObject {
    func isTrusted() -> Bool
    func openSystemSettings()
    /// Calls `mayHaveChanged` whenever the grant may have changed. macOS says nothing when it
    /// does, so this is each time the app comes forward — as it does on the way back from
    /// System Settings.
    func watchForChanges(_ mayHaveChanged: @escaping @MainActor () -> Void)
}

/// What the left mouse button did.
public enum MouseButtonEvent: Sendable {
    case pressed, dragged, released
}

/// The left mouse button in other apps — only watched, never taken: a drag stays the
/// window's own from start to finish.
@MainActor
public protocol MouseWatcher: AnyObject {
    /// Calls `event` for every press, drag step and release until `stopWatching()`; one
    /// watcher at a time.
    func watch(_ event: @escaping @MainActor (MouseButtonEvent) -> Void)
    func stopWatching()
}
