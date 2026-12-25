//
//  AccessibilityMonitor.swift
//  WaffleKit — Presentation / Permission
//
//  The Accessibility grant as observable state, and the window that asks for it.
//  macOS sends no notification when the grant changes, so it is polled — but only
//  while something is waiting on it. Otherwise it is re-read when the app comes
//  forward and before anything that moves a window. The window itself is the
//  screen's (`PermissionWindowPresenter`).
//

import Domain
import Foundation
import Observation

/// The "permission required" window as the monitor drives it.
@MainActor
public protocol PermissionWindowPresenter: AnyObject {
    /// Whether it is on screen.
    var isShowing: Bool { get }
    /// Brings it up, in front of the app that is — made the first time.
    func show()
    /// Closes it, if it is up. The next `show()` makes it again.
    func close()
}

/// Calls `tick` every `interval` until the returned stop is called — a timer of the composition root's.
public typealias RepeatingTicks = @MainActor (_ interval: Duration, _ tick: @escaping @MainActor @Sendable () -> Void)
    -> @MainActor () -> Void

@MainActor
@Observable
public final class AccessibilityMonitor {
    public private(set) var isTrusted: Bool

    /// The "permission required" window. It closes itself when the grant arrives.
    @ObservationIgnored public weak var window: PermissionWindowPresenter?

    @ObservationIgnored private let access: AccessibilityAccess
    @ObservationIgnored private let ticks: RepeatingTicks
    /// Stops the polling — set while it runs.
    @ObservationIgnored private var stopPolling: (@MainActor () -> Void)?
    /// Views currently showing the grant. The permission window counts on its own.
    @ObservationIgnored private var watchers = 0
    /// Where the permission's coming and going is written. Set by the composition root.
    @ObservationIgnored public var developerLog: DeveloperLogWriter?

    public init(access: AccessibilityAccess, ticks: @escaping RepeatingTicks) {
        self.access = access
        self.ticks = ticks
        self.isTrusted = access.isTrusted()
        access.watchForChanges { [weak self] in self?.refresh() }
    }

    public func refresh() {
        let trusted = access.isTrusted()
        if trusted != isTrusted {
            isTrusted = trusted
            developerLog? { [.permissionChanged(granted: trusted)] }
        }
        if trusted { window?.close() }
        updatePolling()
    }

    /// Opens System Settings at the pane, without the system prompt — a prompt stacked
    /// over the Settings window has **Deny** as its default button. The list needs none:
    /// before macOS 27.3 the app is already in it, and from 27.3 it is added there with +.
    public func requestAccess() {
        access.openSystemSettings()
    }

    public func beginWatching() {
        watchers += 1
        refresh()
    }

    public func endWatching() {
        watchers = max(0, watchers - 1)
        updatePolling()
    }

    /// The "permission required" window. It closes itself when the grant arrives.
    public func presentPermissionWindow() {
        refresh()
        guard !isTrusted else { return }
        developerLog? { [.permissionWindowShown] }
        window?.show()
        updatePolling()
    }

    private func updatePolling() {
        let waiting = !isTrusted && (watchers > 0 || window?.isShowing == true)
        if waiting, stopPolling == nil {
            stopPolling = ticks(.seconds(1)) { [weak self] in self?.refresh() }
        } else if !waiting, let stop = stopPolling {
            stop()
            stopPolling = nil
        }
    }
}
