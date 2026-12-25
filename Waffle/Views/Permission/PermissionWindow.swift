//
//  PermissionWindow.swift
//  Waffle — Views / Permission
//
//  The window that asks for the Accessibility permission. `AccessibilityMonitor` says when
//  it comes up and when it goes — it closes itself when the grant arrives.
//

import AppKit
import Presentation
import SwiftUI

final class PermissionWindow: PermissionWindowPresenter {
    private let monitor: AccessibilityMonitor
    private let interface: InterfaceSettingsViewModel
    private let appName: String
    private var window: NSWindow?

    init(monitor: AccessibilityMonitor, interface: InterfaceSettingsViewModel, appName: String) {
        self.monitor = monitor
        self.interface = interface
        self.appName = appName
    }

    var isShowing: Bool { window?.isVisible == true }

    func show() {
        if window == nil {
            let hosting = NSHostingController(rootView: AccessibilityPermissionView(monitor: monitor, appName: appName))
            let window = NSWindow(contentViewController: hosting)
            window.title = appName
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.appearance = interface.appearance.nsAppearance
            // The window is empty until its content is laid out; centred before that, it grows
            // off-centre.
            window.setContentSize(hosting.view.fittingSize)
            window.center()
            self.window = window
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        // Activation is only a request; until it lands the window would wait behind the
        // active app's — the same as Settings.
        window?.orderFrontRegardless()
    }

    func close() {
        window?.close()
        window = nil
    }
}

/// The permission window's content.
struct AccessibilityPermissionView: View {
    let monitor: AccessibilityMonitor
    let appName: String

    var body: some View {
        VStack(spacing: 14) {
            // Decorative; the title carries the message. (`hand.raised` is read out
            // as "blocked", which is the opposite of what this says.)
            Image(systemName: "accessibility")
                .font(.system(size: 34))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            // The permission's name is long from macOS 27 on, so the title must be allowed
            // to wrap — without this it truncates mid-word on every first launch.
            Text("\(AccessibilityPermission.name) Permission Required")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(appName) moves and resizes other apps' windows. macOS allows that only for apps with the \(AccessibilityPermission.name) permission.")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            // The pane itself is not named — the button opens it directly, so the text
            // only says what to do there.
            Text(verbatim: AccessibilityPermission.howToAllow(appName: appName))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open Privacy Settings") { monitor.requestAccess() }
                .keyboardShortcut(.defaultAction)
                .controlSize(.large)
                .padding(.top, 4)
            Text("\(appName) only reads and changes where windows are and how big they are. It never reads what's inside them.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 420)
    }
}
