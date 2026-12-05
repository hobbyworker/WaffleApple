//
//  CornerPaletteSettings.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  Settings ▸ Corner: on or off, and what each spot offers in which order — the default places
//  until the user changes them, and never more than fit in Settings. A spot whose kept list holds
//  something that can't be read offers what can be, and the list is kept aside before a change
//  writes over it.
//

import Foundation

@MainActor
public final class CornerPaletteSettings {
    public enum Default {
        /// Letting go at once still tiles as macOS does, so being on costs nothing.
        public static let isEnabled = true
    }

    /// Two rows of eight in Settings ▸ Corner, the last cell always the one that adds.
    public nonisolated static let maxPlaces = 15

    private let store: SettingsRepository
    private let places: CornerPaletteRepository
    private let newID: () -> UUID
    /// Called when what a spot kept, holding something that couldn't be read, went aside — the developer log tells
    /// of it.
    public var onKeptAside: (@MainActor (ScreenSpot) -> Void)?

    /// `newID` gives each new place its id. The defaults have fixed ids of their own.
    public init(store: SettingsRepository, places: CornerPaletteRepository, newID: @escaping () -> UUID) {
        self.store = store
        self.places = places
        self.newID = newID
    }

    public var isEnabled: Bool {
        get { store.bool(.cornerPaletteEnabled) ?? Default.isEnabled }
        set { store.set(newValue, for: .cornerPaletteEnabled) }
    }

    /// What `spot` offers, in the order it opens out — no more than `maxPlaces`. Nothing kept, or
    /// nothing in it that can be read, is the default list; a list kept empty is none.
    public func items(at spot: ScreenSpot) -> [CornerPaletteItem] {
        guard let kept = places.items(at: spot), !(kept.hasUnreadable && kept.elements.isEmpty) else {
            return spot.defaultItems()
        }
        return Array(kept.elements.prefix(Self.maxPlaces))
    }

    public func setItems(_ items: [CornerPaletteItem], at spot: ScreenSpot) {
        keepUnreadableAside(at: spot)
        places.save(Array(items.prefix(Self.maxPlaces)), at: spot)
    }

    /// The spot back to what it offered at first.
    public func restoreDefaultItems(at spot: ScreenSpot) {
        keepUnreadableAside(at: spot)
        places.remove(at: spot)
    }

    /// What the spot keeps that can't be read isn't written over: the list goes aside first.
    private func keepUnreadableAside(at spot: ScreenSpot) {
        if places.items(at: spot)?.hasUnreadable == true {
            places.keepAside(at: spot)
            onKeptAside?(spot)
        }
    }

    /// A new place to follow `items`: on the grid of the last one — 2 × 2 when there is none —
    /// covering the whole of it. It has a new id.
    public func newItem(after items: [CornerPaletteItem]) -> CornerPaletteItem {
        let grid = items.last?.grid ?? GridSize(columns: 2, rows: 2)
        return CornerPaletteItem(id: newID(), grid: grid, area: grid.everything)
    }

    /// Calls `changed` whenever a setting may have changed, until the watch is cancelled.
    public func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        store.watchChanges(changed)
    }
}
