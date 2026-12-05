//
//  UserDefaultsSettingsRepository.swift
//  WaffleKit — DataLayer
//
//  `SettingsRepository` over UserDefaults. A value is written as its kind, and read as the Windows
//  edition reads the same value changed by hand: a whole number written with a fraction rounds to
//  the nearest, a tie to the even one; a switch written as 1 or 0 is on or off. Anything else of
//  another kind — words, a switch in a number's place, a 2 in a switch's — reads as none, and the
//  setting as its default; so does a whole number past a 32-bit one's range.
//
//  Changes are heard two ways. A write anywhere in this process is announced at once
//  (`UserDefaults.didChangeNotification`). A write from another process — `defaults write` while
//  the app runs — is heard only by key-value observing, and only for a name without a dot, which
//  observing would take for a path: the names the Settings screens followed that way before.
//

import Domain
import Foundation

@MainActor
public final class UserDefaultsSettingsRepository: SettingsRepository {
    private let defaults: UserDefaults
    private var watchers: [Int: @MainActor () -> Void] = [:]
    private var lastWatch = 0
    private var inProcess: NSObjectProtocol?
    private var outside: OutsideWrites?

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    // MARK: - One value

    public func bool(_ setting: Setting) -> Bool? {
        guard let value = defaults.object(forKey: SettingKeys.key(setting)) as? NSNumber else { return nil }
        if value.isSwitch { return value.boolValue }
        switch value.doubleValue {
        case 1: return true
        case 0: return false
        default: return nil
        }
    }

    /// A whole number within a 32-bit one's range — the Windows edition's `int`.
    public func int(_ setting: Setting) -> Int? {
        number(setting).flatMap { Int32(exactly: $0.rounded(.toNearestOrEven)) }.map(Int.init)
    }

    public func double(_ setting: Setting) -> Double? {
        number(setting)
    }

    /// A number, finite and not a switch.
    private func number(_ setting: Setting) -> Double? {
        guard let value = defaults.object(forKey: SettingKeys.key(setting)) as? NSNumber, !value.isSwitch,
              value.doubleValue.isFinite
        else { return nil }
        return value.doubleValue
    }

    public func set(_ value: Bool, for setting: Setting) {
        defaults.set(value, forKey: SettingKeys.key(setting))
    }

    public func set(_ value: Int, for setting: Setting) {
        defaults.set(value, forKey: SettingKeys.key(setting))
    }

    public func set(_ value: Double, for setting: Setting) {
        defaults.set(value, forKey: SettingKeys.key(setting))
    }

    // MARK: - Kept as words

    public func appearance() -> Appearance? {
        switch defaults.object(forKey: SettingKeys.appearance) as? String {
        case "system": .system
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }

    public func setAppearance(_ appearance: Appearance) {
        let name = switch appearance {
        case .system: "system"
        case .light: "light"
        case .dark: "dark"
        }
        defaults.set(name, forKey: SettingKeys.appearance)
    }

    /// Following the system is kept as a choice of its own, apart from never having chosen.
    private static let followSystem = "system"

    public func languageChoice() -> LanguageChoice? {
        guard let code = defaults.object(forKey: SettingKeys.language) as? String else { return nil }
        return code == Self.followSystem ? .followSystem : .language(code)
    }

    public func setLanguageChoice(_ choice: LanguageChoice) {
        switch choice {
        case .followSystem: defaults.set(Self.followSystem, forKey: SettingKeys.language)
        case .language(let code): defaults.set(code, forKey: SettingKeys.language)
        }
    }

    // MARK: - Changes

    /// Every name this reads that key-value observing can follow — those without a dot.
    private static var observableNames: [String] {
        (Setting.allCases.map(SettingKeys.key) + [SettingKeys.appearance, SettingKeys.language])
            .filter { !$0.contains(".") }
    }

    public func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        lastWatch += 1
        watchers[lastWatch] = changed
        startListening()
        let id = lastWatch
        return SettingsWatch { [weak self] in self?.end(id) }
    }

    private func end(_ id: Int) {
        watchers[id] = nil
        if watchers.isEmpty { stopListening() }
    }

    private func changed() {
        for changed in Array(watchers.values) { changed() }
    }

    private func startListening() {
        if inProcess == nil {
            // Every write in this process, a slider being dragged included, is announced at once.
            inProcess = NotificationCenter.default.addObserver(
                forName: UserDefaults.didChangeNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.changed() }
            }
        }
        if outside == nil {
            outside = OutsideWrites(defaults: defaults, names: Self.observableNames) { [weak self] in
                Task { @MainActor in self?.changed() }
            }
        }
    }

    private func stopListening() {
        if let inProcess { NotificationCenter.default.removeObserver(inProcess) }
        inProcess = nil
        outside?.stop()
        outside = nil
    }
}

/// Key-value observing of some names in UserDefaults — how a write from another process is heard.
/// `changed` comes on whatever thread the write is reported on.
private final class OutsideWrites: NSObject, @unchecked Sendable {
    // @unchecked: set in init; `stop()` runs on the main actor or at the end, `observeValue` only calls `changed`.
    private let defaults: UserDefaults
    private let names: [String]
    private let changed: @Sendable () -> Void
    private var stopped = false

    init(defaults: UserDefaults, names: [String], changed: @escaping @Sendable () -> Void) {
        self.defaults = defaults
        self.names = names
        self.changed = changed
        super.init()
        for name in names { defaults.addObserver(self, forKeyPath: name, options: [], context: nil) }
    }

    func stop() {
        guard !stopped else { return }
        stopped = true
        for name in names { defaults.removeObserver(self, forKeyPath: name) }
    }

    deinit {
        stop()
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?,
                               context: UnsafeMutableRawPointer?) {
        changed()
    }
}

extension NSNumber {
    /// Kept as a switch — a property list's true or false — rather than as a number.
    var isSwitch: Bool { CFGetTypeID(self) == CFBooleanGetTypeID() }
}
