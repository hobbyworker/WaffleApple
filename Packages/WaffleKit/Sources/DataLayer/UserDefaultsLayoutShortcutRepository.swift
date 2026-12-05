//
//  UserDefaultsLayoutShortcutRepository.swift
//  WaffleKit — DataLayer
//
//  Saved layouts as one JSON blob in UserDefaults. The key combinations are not in it
//  — the KeyboardShortcuts package keeps those under its own keys.
//

import Domain
import Foundation

@MainActor
public final class UserDefaultsLayoutShortcutRepository: LayoutShortcutRepository {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func load() -> KeptList<LayoutShortcut> {
        guard let value = defaults.object(forKey: SettingKeys.layouts) else {
            return KeptList(elements: [], hasUnreadable: false)
        }
        // A layout that can't be read is left out and the others stay; a blob that can't be read
        // at all — a newer format read by an older build — is none of them. Either way it is kept
        // aside before the next save writes over it (`keepAside`).
        guard let data = value as? Data,
              let records = try? JSONDecoder().decode([Lossy<LayoutShortcutRecord>].self, from: data)
        else { return KeptList(elements: [], hasUnreadable: true) }
        let layouts = records.compactMap { $0.value?.layout }
        return KeptList(elements: layouts, hasUnreadable: layouts.count < records.count)
    }

    public func save(_ layouts: [LayoutShortcut]) {
        guard let data = try? JSONEncoder().encode(layouts.map(LayoutShortcutRecord.init)) else { return }
        defaults.set(data, forKey: SettingKeys.layouts)
    }

    public func keepAside() {
        defaults.keepAside(SettingKeys.layouts)
    }
}
