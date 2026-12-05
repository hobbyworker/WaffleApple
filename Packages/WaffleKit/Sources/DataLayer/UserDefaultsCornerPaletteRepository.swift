//
//  UserDefaultsCornerPaletteRepository.swift
//  WaffleKit — DataLayer
//
//  What each spot of the corner palette offers, as one JSON list per spot in UserDefaults — as the
//  layouts are kept, so the settings file carries each list whole.
//

import Domain
import Foundation

@MainActor
public final class UserDefaultsCornerPaletteRepository: CornerPaletteRepository {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func items(at spot: ScreenSpot) -> KeptList<CornerPaletteItem>? {
        guard let value = defaults.object(forKey: SettingKeys.cornerPlaces(spot)) else { return nil }
        // A place that can't be read is left out and the others stay; a list that can't be read at
        // all is none of them. Either way it is kept aside before the next change writes over it
        // (`keepAside`).
        guard let data = value as? Data,
              let records = try? JSONDecoder().decode([Lossy<CornerPaletteItemRecord>].self, from: data)
        else { return KeptList(elements: [], hasUnreadable: true) }
        let places = records.compactMap { $0.value?.place }
        return KeptList(elements: spot.keptItems(places), hasUnreadable: places.count < records.count)
    }

    public func save(_ items: [CornerPaletteItem], at spot: ScreenSpot) {
        guard let data = try? JSONEncoder().encode(items.map(CornerPaletteItemRecord.init)) else { return }
        defaults.set(data, forKey: SettingKeys.cornerPlaces(spot))
    }

    public func remove(at spot: ScreenSpot) {
        defaults.removeObject(forKey: SettingKeys.cornerPlaces(spot))
    }

    public func keepAside(at spot: ScreenSpot) {
        defaults.keepAside(SettingKeys.cornerPlaces(spot))
    }
}
