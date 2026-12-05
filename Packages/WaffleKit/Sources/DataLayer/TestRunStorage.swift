//
//  TestRunStorage.swift
//  WaffleKit — DataLayer
//
//  Where a launch the tests started keeps what it remembers. The app that hosts the tests is
//  the installed app's own build — the same bundle identifier, so the same defaults domain, the
//  same Application Support folder and the same login item: out of the box it would read the
//  user's settings and write over them. A test's launch keeps them apart instead, emptied each
//  time it starts. The composition root only picks these; the emptying is here.
//

import Foundation
import Domain
import KeyboardShortcuts

public enum TestRunStorage {
    /// The tests' own name for what an app keeps — its bundle identifier, then `.tests`: the
    /// defaults domain and the Application Support folder of a test's launch.
    public static func name(for appIdentifier: String) -> String {
        appIdentifier + ".tests"
    }

    /// The defaults domain `name`, emptied — each run starts as a first launch.
    ///
    /// AppKit keeps the Settings window's frame in the app's own defaults whatever the app keeps
    /// its settings in. The launch's arguments — this process's alone, written nowhere — say that
    /// none is kept, so a test's launch doesn't read the one the user left. That only hides it:
    /// AppKit still writes the frame of an opened window back to the app's own defaults, so the
    /// tests open no window that keeps one.
    @MainActor
    public static func emptiedDefaults(_ name: String) -> UserDefaults {
        // Never nil: the name is neither the global domain nor the app's own.
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        setArgument("", forKey: SettingKeys.settingsWindowFrame)
        return defaults
    }

    /// The Application Support folder `name`, emptied — handed back as the folder name the
    /// stores take.
    public static func emptiedFolder(_ name: String) -> String {
        emptiedFolder(name, in: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first)
    }

    /// The same in `support` — a test's temporary folder; nothing when it can't be resolved.
    static func emptiedFolder(_ name: String, in support: URL?) -> String {
        if let support {
            let fileManager = FileManager.default
            let folder = support.appendingPathComponent(name, isDirectory: true)
            if fileManager.fileExists(atPath: folder.path) {
                try? fileManager.removeItem(at: folder)
            }
        }
        return name
    }

    /// `value` under `key` in this process's arguments — read before the app's own defaults, and
    /// written nowhere.
    @MainActor
    static func setArgument(_ value: Any, forKey key: String) {
        var arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        arguments[key] = value
        UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain)
    }
}

/// The app's place in macOS for a launch the tests started — the test host has the user's app's
/// identity, so its login item and its defaults are the user's. The layout direction goes to this
/// process's arguments alone: AppKit reads it there before the app's own defaults, so the app is
/// laid out by the language the tests run in and nothing is written. The next launch's languages
/// go to the tests' own defaults — no launch reads them. The login item is kept while it runs and
/// never handed to the system, and a relaunch does nothing: the tests run in this copy.
@MainActor
public final class TestRunAppSystem: AppSystem {
    /// For what touches only this process or the tests' defaults — the Dock icon and the languages.
    private let app: MacAppSystem
    private var opensAtLogin = false

    /// `defaults`: the tests' own.
    public init(defaults: UserDefaults) {
        app = MacAppSystem(defaults: defaults)
    }

    public var launchesAtLogin: Bool {
        opensAtLogin
    }

    public func setLaunchesAtLogin(_ on: Bool) -> Bool {
        opensAtLogin = on
        return true
    }

    public func showDockIcon(_ shows: Bool) {
        app.showDockIcon(shows)
    }

    public func setPreferredLanguages(_ codes: [String]?) {
        app.setPreferredLanguages(codes)
    }

    /// Off is written as off, not left out — left out, AppKit would read what the app's own
    /// defaults hold.
    public func setRightToLeftLayout(_ on: Bool) {
        TestRunStorage.setArgument(on, forKey: SettingKeys.textDirection)
    }

    public var thisLaunch: LaunchFacts {
        app.thisLaunch
    }

    public func relaunch() async -> RelaunchFailure? { nil }
}

/// The hotkeys of a launch the tests started: kept while it runs and never handed to the system —
/// a test host holding the user's keys would answer them in place of the app — and never put in
/// the app's own defaults, where the hotkey package keeps them whatever the settings use.
@MainActor
public final class HotkeysInMemory: HotkeyGateway {
    private var kept: [ShortcutSlot: Hotkey] = [:]

    public init() {}

    public func keys(in slot: ShortcutSlot) -> Hotkey? {
        kept[slot]
    }

    public func setKeys(_ keys: Hotkey?, in slot: ShortcutSlot) {
        kept[slot] = keys
    }

    public func keys(in slot: ShortcutSlot, match press: KeyPress) -> Bool {
        guard let keys = kept[slot] else { return false }
        return KeyboardShortcuts.Shortcut(carbonKeyCode: keys.keyCode, carbonModifiers: keys.modifiers)
            == KeyboardShortcutsHotkeys.shortcut(of: press)
    }

    public func copyKeys(from source: ShortcutSlot, to destination: ShortcutSlot) {
        kept[destination] = kept[source]
    }

    public func clearKeys(in slot: ShortcutSlot) {
        kept[slot] = nil
    }

    public func watch(_ slot: ShortcutSlot, _ pressed: @escaping @MainActor () -> Void) {}

    public func stopWatching(_ slot: ShortcutSlot) {}

    public func isAvailable(_ keys: Hotkey) -> Bool {
        true
    }
}
