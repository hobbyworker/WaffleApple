//
//  AppLaunch.swift
//  WaffleKit — Presentation
//
//  What the app does as it starts, step by step — the entry points call each step at its moment.
//  Which steps there are and in what order is decided here; the composition root only builds this.
//

import Domain

@MainActor
public final class AppLaunch {
    private let interface: InterfaceSettingsViewModel
    private let hotkeys: HotkeyCoordinator
    private let cornerPalette: CornerPaletteController
    private let accessibility: AccessibilityMonitor
    private let language: String?
    private let isHostingTests: Bool
    private let version: String
    private let launchAtLogin: LaunchAtLogin
    /// Where the start is written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    /// - Parameters:
    ///   - language: the language this launch runs in.
    ///   - isHostingTests: the app only hosts unit tests — then nothing watches the mouse or asks
    ///     for the permission.
    ///   - version: the app's version — the developer log's first line of a run tells it, and how the app started,
    ///     from `launchAtLogin`. The system says how only while it is starting the app: it is asked as launching finishes.
    public init(interface: InterfaceSettingsViewModel, hotkeys: HotkeyCoordinator,
                cornerPalette: CornerPaletteController, accessibility: AccessibilityMonitor,
                language: String?, isHostingTests: Bool, version: String,
                launchAtLogin: LaunchAtLogin) {
        self.interface = interface
        self.hotkeys = hotkeys
        self.cornerPalette = cornerPalette
        self.accessibility = accessibility
        self.language = language
        self.isHostingTests = isHostingTests
        self.version = version
        self.launchAtLogin = launchAtLogin
    }

    /// First, before anything is laid out: the layout direction of this launch's language.
    public func prepare() {
        interface.matchLayoutDirection(toLanguage: language)
    }

    /// The earliest point the app object exists — the kept Dock choice, before `LSUIElement` wins.
    public func willFinishLaunching() {
        interface.applyStoredDockIcon()
    }

    /// Whether clicking the Dock icon brings up Settings — the one window a person opens by hand —
    /// rather than whatever the app framework would bring back: only when nothing of the app's shows.
    public nonisolated static func reopenShowsSettings(hasVisibleWindows: Bool) -> Bool {
        !hasVisibleWindows
    }

    /// Once the run loop is up: the hotkeys, then the corner palette, then the permission window if
    /// it is needed — the app's own window, never the system prompt as well.
    public func didFinishLaunching() {
        let facts = launchAtLogin.thisLaunch
        let kind = LaunchKind.of(isRelaunch: facts.isRelaunch, openEvent: facts.openEvent,
                                 launchesAtLogin: launchAtLogin.isOn)
        developerLog? { [.started(kind, version: version)] }
        hotkeys.install()
        guard !isHostingTests else { return }
        cornerPalette.start()
        accessibility.presentPermissionWindow()
    }
}
