//
//  AccessibilityPermissionRepository.swift
//  WaffleKit — DataLayer
//
//  `AccessibilityPermissionGateway` over the TCC Accessibility check. Only meaningful
//  outside the App Sandbox: inside it `isTrusted()` says yes but every AX call fails.
//

import AppKit
import ApplicationServices
import Domain

@MainActor
public final class AccessibilityPermissionRepository: AccessibilityPermissionGateway {
    private var activationObserver: NSObjectProtocol?

    public init() {}

    public func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    public func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        else { return }
        NSWorkspace.shared.open(url)
    }

    public func watchForChanges(_ mayHaveChanged: @escaping @MainActor () -> Void) {
        if let activationObserver {
            NotificationCenter.default.removeObserver(activationObserver)
        }
        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated { mayHaveChanged() }
        }
    }
}
