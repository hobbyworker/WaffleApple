//
//  KeptAside.swift
//  WaffleKit — DataLayer
//
//  A list written whole that holds something the app can't read — a form a newer version wrote,
//  one changed by hand — is copied as it is under a name of its own (`SettingKeys.aside`) before
//  the app writes the list again, so the write never takes it. The copy stays on this Mac: the
//  settings file doesn't carry it, and only Reset All Settings removes it.
//

import Foundation

extension UserDefaults {
    /// Copies what `key` holds under the first of its aside names that is free — or does nothing
    /// when one of them holds the same already, or `key` holds nothing.
    func keepAside(_ key: String) {
        guard let value = object(forKey: key) as? NSObject else { return }
        var number = 1
        while let kept = object(forKey: SettingKeys.aside(of: key, number)) {
            if value.isEqual(kept) { return }
            number += 1
        }
        set(value, forKey: SettingKeys.aside(of: key, number))
    }
}
