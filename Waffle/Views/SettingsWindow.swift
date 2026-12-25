//
//  SettingsWindow.swift
//  Waffle — Views
//
//  Opening the Settings window from AppKit callers — the menu-bar item, the panel's gear, a click
//  on the Dock icon with no window open. SwiftUI's `openSettings` only works inside a view.
//

import AppKit
import SwiftUI

@MainActor
final class SettingsWindowOpener {
    /// Settings' window, reported by Settings itself (`SettingsWindowReader`) — SwiftUI doesn't
    /// hand it out, and `show()` brings it forward by hand.
    weak var window: NSWindow? {
        didSet { bringForward() }
    }
    private var asked = false
    /// The pane Settings is asked to show — Settings takes it as the pane it keeps (`PreferenceView`).
    let paneRequest = SettingsPaneRequest()

    /// Fires the app menu's **Settings… ⌘,** item, which SwiftUI keeps in `NSApp.mainMenu` even
    /// in accessory mode. `showSettingsWindow:` is refused. With a `pane`, Settings shows that pane —
    /// asked for first, so it does whether Settings is up or not.
    func show(pane: String? = nil) {
        if let pane { paneRequest.pane = pane }
        // 액세서리 앱은 스스로 앞으로 나오지 않는다 — 먼저 활성화해야 설정 창이 키가 된다.
        NSApp.activate(ignoringOtherApps: true)
        guard let appMenu = NSApp.mainMenu?.items.first?.submenu,
              let index = appMenu.items.firstIndex(where: {
                  $0.keyEquivalent == "," && $0.keyEquivalentModifierMask == .command
              })
        else { return }
        asked = true
        appMenu.performActionForItem(at: index)
        // Activation is only a request: it can land late, or not at all, and until it does
        // a window ordered front stays behind the active app's. So Settings comes forward
        // on its own — now if it is up, else once it reports itself or on the next pass.
        bringForward()
        Task { @MainActor [weak self] in self?.bringForward() }
    }

    private func bringForward() {
        guard asked, let window, window.isVisible else { return }
        asked = false
        window.orderFrontRegardless()
        window.makeKey()
    }
}

/// A pane asked for from outside Settings — the panel's button beside the gear, a notice. Settings shows it and
/// keeps it as its own pane, then clears the request.
@MainActor
@Observable
final class SettingsPaneRequest {
    var pane: String?
}

/// Hands Settings' window to the opener, which brings it forward when it opens.
struct SettingsWindowReader: NSViewRepresentable {
    let opener: SettingsWindowOpener
    let appName: String

    func makeNSView(context: Context) -> NSView { ReportingView(opener: opener, appName: appName) }
    func updateNSView(_ nsView: NSView, context: Context) { (nsView as? ReportingView)?.nameWindow() }

    private final class ReportingView: NSView {
        private let opener: SettingsWindowOpener
        private let appName: String

        init(opener: SettingsWindowOpener, appName: String) {
            self.opener = opener
            self.appName = appName
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            opener.window = window
            nameWindow()
        }

        /// Names the window in the app's language on macOS 14, where SwiftUI has no translation for the title and
        /// writes "<app> Settings" in English — on the next pass, after SwiftUI has.
        func nameWindow() {
            if #unavailable(macOS 15) {
                Task { @MainActor [weak self] in
                    guard let self, let window else { return }
                    let title = String(localized: "\(appName) Settings")
                    if window.title != title { window.title = title }
                }
            }
        }
    }
}
