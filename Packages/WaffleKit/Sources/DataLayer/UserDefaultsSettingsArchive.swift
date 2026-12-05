//
//  UserDefaultsSettingsArchive.swift
//  WaffleKit — DataLayer
//
//  What Export Settings… / Import Settings… / Reset All Settings… do to UserDefaults:
//
//  - Export and import carry the parts of the settings they are asked for (`SettingsPart` —
//    which ones, and whether an import replaces or adds to them, are the domain's). Here is only
//    where each part is kept: `keys` below — every setting, the corner palette's places, the
//    layouts and their key combinations, the language for the next launch — and the values the
//    panes and the feature from outside this repository list. A new `Setting` doesn't compile
//    until it has a kind here, so it can't be left out.
//  - Reset wipes the app's whole persistent domain. It isn't driven by a list, so it can't go
//    stale — "all settings" has to mean all of them.
//
//  The file is a property list of those values plus the app's mark.
//

import Domain
import Foundation

@MainActor
public final class UserDefaultsSettingsArchive: SettingsArchive {
    private let defaults: UserDefaults
    /// The persistent domain `defaults` writes to — the bundle ID, for the app.
    private let domain: String
    /// Values from outside this repository that travel too — strings and switches, under the keys
    /// the panes and the feature list.
    private let extraStringKeys: Set<String>
    private let extraBoolKeys: Set<String>

    public init(defaults: UserDefaults, domain: String, extraStringKeys: [String] = [],
                extraBoolKeys: [String] = []) {
        self.defaults = defaults
        self.domain = domain
        self.extraStringKeys = Set(extraStringKeys)
        self.extraBoolKeys = Set(extraBoolKeys)
    }

    /// Marks a file as this app's. Other apps write settings files with some of the
    /// same keys (`showsDockIcon`, `appearanceMode`, `AppleLanguages`…); without the
    /// mark, picking one by mistake would wipe the grid and bring in its choices.
    public nonisolated static let formatKey = "WaffleSettingsFormat"
    public nonisolated static let formatVersion = 1

    /// An XML property list.
    public let fileExtension = "plist"

    // MARK: - Export

    /// The kept values of `parts` as they are now. A value still at its default isn't stored, so it
    /// isn't in the file either.
    func settings(in parts: [SettingsPart]) -> [String: Any] {
        (defaults.persistentDomain(forName: domain) ?? [:]).filter { kind(of: $0.key, in: parts) != nil }
    }

    /// The values of `parts` plus the mark. Written even when nothing has been changed, so the
    /// button never silently does nothing.
    public func exportData(_ parts: [SettingsPart]) -> Data? {
        var file = settings(in: parts)
        file[Self.formatKey] = Self.formatVersion
        return try? PropertyListSerialization.data(fromPropertyList: file, format: .xml, options: 0)
    }

    // MARK: - Import

    /// The kept values of `clearing` go, then the file's values of `taking` come in. A value of the
    /// wrong type is skipped, and nothing outside `taking` comes in. Throws without changing
    /// anything if the file isn't this app's.
    public func importData(_ data: Data, taking: [SettingsPart], clearing: [SettingsPart]) throws(SettingsImportError) {
        guard let file = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any],
              let version = file[Self.formatKey] as? Int
        else { throw SettingsImportError.notASettingsFile }
        guard version <= Self.formatVersion else { throw SettingsImportError.newerFormat }

        for key in settings(in: clearing).keys { defaults.removeObject(forKey: key) }
        for (key, value) in file where accepts(key, value, in: taking) {
            defaults.set(value, forKey: key)
        }
    }

    // MARK: - Reset

    /// "All settings", literally: the whole domain, which is what first-run state is.
    /// Launch at login lives in a system service, not in the domain, and stays.
    public func removeAll() {
        defaults.removePersistentDomain(forName: domain)
    }

    // MARK: - Where each part is kept

    /// What an imported value has to look like. A settings file is a plain plist that
    /// anyone can edit, and UserDefaults keeps any plist type under any key.
    private enum Kind { case bool, number, string, strings, data, shortcut }

    /// Every key a part is kept under, and its kind. **One list** for export, import and validation
    /// alike: a key that exports but won't import fails silently.
    private static let keys: [String: (part: SettingsPart, kind: Kind)] = {
        var keys: [String: (part: SettingsPart, kind: Kind)] = [:]
        for setting in Setting.allCases {
            keys[SettingKeys.key(setting)] = (.settings, kind(of: setting))
        }
        for spot in ScreenSpot.allCases {
            keys[SettingKeys.cornerPlaces(spot)] = (.cornerPlaces, .data)
        }
        keys[SettingKeys.layouts] = (.layouts, .data)
        keys[SettingKeys.appearance] = (.appearance, .string)
        keys[SettingKeys.language] = (.language, .string)
        keys[SettingKeys.appleLanguages] = (.language, .strings)   // the language the picker set for the next launch
        return keys
    }()

    private static func kind(of setting: Setting) -> Kind {
        switch setting {
        case .columns, .rows, .lastColumns, .lastRows,
             .marginTop, .marginLeft, .marginBottom, .marginRight, .gapHorizontal, .gapVertical,
             .backgroundOpacity, .gridOpacity, .lastLayoutColumns, .lastLayoutRows:
            .number
        case .startsWithDefaultGrid, .edgeMarginsEnabled, .gapsEnabled, .keepsPanelOpen, .showsResizePreview,
             .showsGridControls, .cyclesScreens, .cornerPaletteEnabled, .showsDockIcon, .developerMode:
            .bool
        }
    }

    /// The kind of value `key` holds, when it is kept for one of `parts`; nil for any other key.
    private func kind(of key: String, in parts: [SettingsPart]) -> Kind? {
        let entry: (part: SettingsPart, kind: Kind)? =
            if let known = Self.keys[key] { known }
            else if KeyboardShortcutsHotkeys.isRecordedKeys(key) { (.shortcutKeys, .shortcut) }
            // The app's own that no part carries — a list kept aside, the editor's scratch
            // recording — stay on this Mac, whatever the panes list.
            else if SettingKeys.isAppsOwn(key) { nil }
            else if extraStringKeys.contains(key) { (.outside, .string) }
            else if extraBoolKeys.contains(key) { (.outside, .bool) }
            else { nil }
        guard let entry, parts.contains(entry.part) else { return nil }
        return entry.kind
    }

    private func accepts(_ key: String, _ value: Any, in parts: [SettingsPart]) -> Bool {
        guard let kind = kind(of: key, in: parts) else { return false }
        switch kind {
        // Plist booleans and numbers both arrive as NSNumber. A switch is taken as reading takes it —
        // true or false, or 1 or 0 — and a number is any finite one but a switch.
        case .bool:
            guard let number = value as? NSNumber else { return false }
            return number.isSwitch || number.doubleValue == 0 || number.doubleValue == 1
        case .number:
            guard let number = value as? NSNumber else { return false }
            return !number.isSwitch && number.doubleValue.isFinite
        case .string: return value is String
        case .strings: return (value as? [Any])?.allSatisfy { $0 is String } == true
        case .data: return value is Data
        // A combination is stored as a JSON string; `false` means "turned off".
        case .shortcut: return value is String || (value as? NSNumber)?.boolValue == false
        }
    }
}
