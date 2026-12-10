//
//  AXWindowRepository.swift
//  WaffleKit — DataLayer
//
//  `WindowGateway` over the Accessibility API — the ONE place Waffle touches other
//  apps' windows, so nothing outside DataLayer has to know the permission exists. Must
//  live as long as the app: the focus watch hands AX a bare pointer to it.
//

import AppKit
import ApplicationServices
import Domain

@MainActor
public final class AXWindowRepository: WindowGateway {
    /// The AX element behind the front-window handle handed out last. Those use cases
    /// read the front window and move it in the same call, so one entry is enough.
    private var lastTarget: (handle: WindowHandle, window: AXUIElement)?
    /// The window `window(at:)` found last. Kept apart from `lastTarget`: a drag lasts a
    /// while, and a kept-open panel reads the front window meanwhile.
    private var pointedTarget: (handle: WindowHandle, window: AXUIElement)?
    private let ownPID = ProcessInfo.processInfo.processIdentifier
    /// An app's icon doesn't change while it runs: drawn once for each app and size.
    private var icons: [IconKey: AppIcon] = [:]

    private struct IconKey: Hashable {
        let app: URL
        let side: Int
    }

    /// Give up on another app after a second. The AX call is a synchronous round trip,
    /// and the system default would stall Waffle for several seconds on a hung app.
    private static let messagingTimeout: Float = 1

    public init() {}

    public func frontmostWindow() -> TargetWindow? {
        guard let pid = frontmostExternalPID() else { return nil }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, Self.messagingTimeout)
        guard let window = Self.element(app, kAXFocusedWindowAttribute).flatMap(Self.asWindow)
                ?? Self.element(app, kAXMainWindowAttribute).flatMap(Self.asWindow)
                ?? Self.firstWindow(app),
              let frame = Self.frame(of: window)
        else { return nil }
        let handle = WindowHandle(processID: pid, token: Int(bitPattern: CFHash(window)))
        lastTarget = (handle, window)
        return TargetWindow(handle: handle, frame: frame)
    }

    public func window(at point: CGPoint) -> TargetWindow? {
        let systemWide = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(systemWide, Self.messagingTimeout)
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(systemWide, Float(point.x), Float(point.y), &hit) == .success,
              let hit, let window = Self.window(containing: hit)
        else { return nil }
        var pid: pid_t = 0
        guard AXUIElementGetPid(window, &pid) == .success, pid != ownPID,
              let frame = Self.frame(of: window)
        else { return nil }
        let handle = WindowHandle(processID: pid, token: Int(bitPattern: CFHash(window)))
        pointedTarget = (handle, window)
        return TargetWindow(handle: handle, frame: frame)
    }

    public func frame(of handle: WindowHandle) -> CGRect? {
        element(for: handle).flatMap(Self.frame(of:))
    }

    private func element(for handle: WindowHandle) -> AXUIElement? {
        if let lastTarget, lastTarget.handle == handle { return lastTarget.window }
        if let pointedTarget, pointedTarget.handle == handle { return pointedTarget.window }
        return nil
    }

    public func appName(of handle: WindowHandle) -> String? {
        NSRunningApplication(processIdentifier: handle.processID)?.localizedName
    }

    public func appIcon(of handle: WindowHandle, side: Int) -> AppIcon? {
        guard side > 0, let app = NSRunningApplication(processIdentifier: handle.processID),
              let image = app.icon
        else { return nil }
        let key = (app.bundleURL ?? app.executableURL).map { IconKey(app: $0, side: side) }
        if let key, let icon = icons[key] { return icon }
        let icon = Self.pixels(of: image, side: side)
        if let key, let icon { icons[key] = icon }
        return icon
    }

    /// The image drawn into `side` × `side` pixels — the representation that suits that size — as the Domain
    /// keeps an icon: RGBA, premultiplied, sRGB, top row first.
    static func pixels(of image: NSImage, side: Int) -> AppIcon? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                          bytesPerRow: side * 4, space: space,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            image.draw(in: NSRect(x: 0, y: 0, width: side, height: side), from: .zero, operation: .copy, fraction: 1)
            NSGraphicsContext.restoreGraphicsState()
            return true
        }
        return drawn ? AppIcon(width: side, height: side, pixels: pixels) : nil
    }

    public func setFrame(_ frame: CGRect, of handle: WindowHandle) -> CGRect? {
        guard let window = element(for: handle) else { return nil }
        let app = AXUIElementCreateApplication(handle.processID)
        AXUIElementSetMessagingTimeout(app, Self.messagingTimeout)

        // Chromium and Electron apps animate every frame change while
        // "AXEnhancedUserInterface" is on, turning a placement into a slide that can
        // stop short.
        let enhanced = "AXEnhancedUserInterface" as CFString
        var enhancedValue: CFTypeRef?
        let wasEnhanced = AXUIElementCopyAttributeValue(app, enhanced, &enhancedValue) == .success
            && (enhancedValue as? Bool) == true
        if wasEnhanced { _ = AXUIElementSetAttributeValue(app, enhanced, kCFBooleanFalse) }
        defer { if wasEnhanced { _ = AXUIElementSetAttributeValue(app, enhanced, kCFBooleanTrue) } }

        // Size, position, size. Either one alone can be refused (too big for the target
        // display, or running off the current one); the second size settles the clamp.
        let start = Self.frame(of: window)
        let sized = Self.set(window, size: frame.size)
        let moved = Self.set(window, position: frame.origin)
        _ = Self.set(window, size: frame.size)
        guard sized || moved else { return nil }
        var took = Self.frame(of: window) ?? frame
        // Sent to another display, a window can still have that second size clamped to the
        // display it just left: the app takes the new one a moment later. Give it that moment
        // and the size once more — a few times at most, as an app may never take it.
        if let start, Self.crossesScreens(from: start, to: frame) {
            var tries = 0
            while !Self.isClose(took.size, frame.size), tries < Self.settleTries {
                usleep(Self.settleWait)
                _ = Self.set(window, size: frame.size)
                took = Self.frame(of: window) ?? took
                tries += 1
            }
        }
        return took
    }

    /// How long an app is given to take a window's new display, and how many times.
    private static let settleWait: useconds_t = 25_000
    private static let settleTries = 4

    /// Whether a window sent from `start` to `frame` (window space — top-left, y down) changes screens: each one's
    /// screen as the Domain picks it — the one it covers most (`ScreenArrangement`).
    private static func crossesScreens(from start: CGRect, to frame: CGRect) -> Bool {
        let screens = NSScreenRepository.displayScreens()
        return ScreenArrangement.screen(containing: start, among: screens)?.id
            != ScreenArrangement.screen(containing: frame, among: screens)?.id
    }

    private static func isClose(_ a: CGSize, _ b: CGSize) -> Bool {
        abs(a.width - b.width) <= 2 && abs(a.height - b.height) <= 2
    }

    // MARK: - Watching the front window

    private var frontWindowChanged: (@MainActor () -> Void)?
    private var activationObserver: NSObjectProtocol?
    /// Focus moving between windows of the SAME app raises no app-level notification,
    /// so the front app — one at a time — is watched through AX as well.
    private var focusWatch: (pid: pid_t, app: AXUIElement, observer: AXObserver)?

    public func watchFrontWindow(_ changed: @escaping @MainActor () -> Void) {
        frontWindowChanged = changed
        if activationObserver == nil {
            activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
            ) { [weak self] note in
                let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                let pid = app?.processIdentifier
                MainActor.assumeIsolated { self?.appActivated(pid) }
            }
        }
        watchFocus(of: frontmostExternalPID())
    }

    public func stopWatchingFrontWindow() {
        frontWindowChanged = nil
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
        activationObserver = nil
        watchFocus(of: nil)
    }

    private func appActivated(_ pid: pid_t?) {
        // Waffle's own window coming forward leaves the target unchanged.
        guard frontWindowChanged != nil, let pid, pid != ownPID else { return }
        // Watch first, then tell — a focus change in between is caught either way.
        watchFocus(of: pid)
        frontWindowChanged?()
    }

    private func watchFocus(of pid: pid_t?) {
        guard pid != focusWatch?.pid else { return }
        if let focusWatch {
            AXObserverRemoveNotification(focusWatch.observer, focusWatch.app,
                                         kAXFocusedWindowChangedNotification as CFString)
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(focusWatch.observer),
                                  .defaultMode)
        }
        focusWatch = nil
        guard let pid else { return }

        var created: AXObserver?
        guard AXObserverCreate(pid, { _, _, _, refcon in
            guard let refcon else { return }
            let repository = Unmanaged<AXWindowRepository>.fromOpaque(refcon).takeUnretainedValue()
            MainActor.assumeIsolated { repository.frontWindowChanged?() }
        }, &created) == .success, let observer = created
        else { return }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, Self.messagingTimeout)
        guard AXObserverAddNotification(observer, app, kAXFocusedWindowChangedNotification as CFString,
                                        Unmanaged.passUnretained(self).toOpaque()) == .success
        else { return }
        // Default mode only: nothing moves the panel while the mouse is down on it.
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        focusWatch = (pid, app, observer)
    }

    // MARK: - Which app is "in front"

    /// The frontmost app, or — when that is Waffle itself — the owner of the topmost
    /// ordinary window behind it. The window list comes back front-to-back and its
    /// owner and layer fields need no permission (window NAMES would; they aren't read).
    private func frontmostExternalPID() -> pid_t? {
        if let app = NSWorkspace.shared.frontmostApplication, app.processIdentifier != ownPID {
            return app.processIdentifier
        }
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                              kCGNullWindowID) as? [[String: Any]] ?? []
        for info in list {
            guard (info[kCGWindowLayer as String] as? Int) == 0,
                  let pid = info[kCGWindowOwnerPID as String] as? pid_t, pid != ownPID
            else { continue }
            return pid
        }
        return nil
    }

    // MARK: - AX plumbing

    private static func element(_ parent: AXUIElement, _ attribute: String) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(parent, attribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID()
        else { return nil }
        return unsafeDowncast(value, to: AXUIElement.self)
    }

    /// The window an element belongs to: itself, the window it names, or the nearest
    /// window up its parents — some apps' title-bar parts don't name their window.
    private static func window(containing element: AXUIElement) -> AXUIElement? {
        var current: AXUIElement? = element
        for _ in 0..<20 {
            guard let candidate = current else { return nil }
            if let window = asWindow(candidate) { return window }
            if let window = Self.element(candidate, kAXWindowAttribute).flatMap(asWindow) { return window }
            current = Self.element(candidate, kAXParentAttribute)
        }
        return nil
    }

    private static func firstWindow(_ app: AXUIElement) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value) == .success
        else { return nil }
        return (value as? [AXUIElement])?.first { asWindow($0) != nil }
    }

    /// The element, if it is a window — its role says so. An app may hand out something else where a window is asked
    /// for: Finder, with no window open, gives the desktop (a scroll area the size of the screen) as its focused,
    /// main and only window, and as the window of every icon on it. That is never a window to place.
    private static func asWindow(_ element: AXUIElement) -> AXUIElement? {
        var role: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &role) == .success,
              (role as? String) == kAXWindowRole
        else { return nil }
        return element
    }

    static func frame(of window: AXUIElement) -> CGRect? {
        guard let origin = point(window, kAXPositionAttribute),
              let size = size(window, kAXSizeAttribute)
        else { return nil }
        return CGRect(origin: origin, size: size)
    }

    private static func point(_ element: AXUIElement, _ attribute: String) -> CGPoint? {
        guard let value = axValue(element, attribute) else { return nil }
        var point = CGPoint.zero
        return AXValueGetValue(value, .cgPoint, &point) ? point : nil
    }

    private static func size(_ element: AXUIElement, _ attribute: String) -> CGSize? {
        guard let value = axValue(element, attribute) else { return nil }
        var size = CGSize.zero
        return AXValueGetValue(value, .cgSize, &size) ? size : nil
    }

    private static func axValue(_ element: AXUIElement, _ attribute: String) -> AXValue? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXValueGetTypeID()
        else { return nil }
        return unsafeDowncast(value, to: AXValue.self)
    }

    private static func set(_ window: AXUIElement, position: CGPoint) -> Bool {
        var position = position
        guard let value = AXValueCreate(.cgPoint, &position) else { return false }
        return AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value) == .success
    }

    private static func set(_ window: AXUIElement, size: CGSize) -> Bool {
        var size = size
        guard let value = AXValueCreate(.cgSize, &size) else { return false }
        return AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, value) == .success
    }
}
