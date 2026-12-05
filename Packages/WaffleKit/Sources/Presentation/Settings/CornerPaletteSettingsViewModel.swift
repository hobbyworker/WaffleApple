//
//  CornerPaletteSettingsViewModel.swift
//  WaffleKit — Presentation / Settings
//
//  Settings ▸ Corner: the switch, and each spot's places in the order they open out — changed one
//  at a time and kept at once. Which spot is picked is the screen's own.
//

import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class CornerPaletteSettingsViewModel {
    /// Two rows of eight, the last cell always the one that adds.
    public static let maxPlaces = CornerPaletteSettings.maxPlaces

    public var isEnabled = CornerPaletteSettings.Default.isEnabled {
        didSet { if !isReading { settings.isEnabled = isEnabled } }
    }

    /// Every spot's places, as they are kept.
    public private(set) var places: [PaletteSpot: [PalettePlace]] = [:]

    @ObservationIgnored private let settings: CornerPaletteSettings
    @ObservationIgnored private var watch: SettingsWatch?
    @ObservationIgnored private var isReading = false

    public init(settings: CornerPaletteSettings) {
        self.settings = settings
        read()
        watch = settings.watchChanges { [weak self] in self?.read() }
    }

    public func places(at spot: PaletteSpot) -> [PalettePlace] {
        places[spot] ?? []
    }

    /// Whether holding at `spot` opens anything.
    public func opens(at spot: PaletteSpot) -> Bool {
        spot.opens(places(at: spot))
    }

    /// Whether `spot` has room for another place.
    public func canAddPlace(at spot: PaletteSpot) -> Bool {
        places(at: spot).count < Self.maxPlaces
    }

    /// The editor of a place to add to `spot`, not kept yet: on the grid of its last place, its
    /// area still to be drawn.
    public func newPlaceEditor(at spot: PaletteSpot) -> PlaceEditor {
        PlaceEditor(PalettePlace(settings.newItem(after: places(at: spot).map(\.item))), isNew: true,
                    spot: spot, settings: self)
    }

    /// The editor of the place `id` in `spot`'s list; nil when it isn't there.
    public func placeEditor(for id: UUID, at spot: PaletteSpot) -> PlaceEditor? {
        places(at: spot).first { $0.id == id }.map { PlaceEditor($0, isNew: false, spot: spot, settings: self) }
    }

    /// `place` in `spot`'s list — where it was, or last when it is new and there is room.
    func save(_ place: PalettePlace, at spot: PaletteSpot) {
        var list = places(at: spot)
        if let index = list.firstIndex(where: { $0.id == place.id }) {
            list[index] = place
        } else if canAddPlace(at: spot) {
            list.append(place)
        } else {
            return
        }
        keep(list, at: spot)
    }

    public func delete(_ id: UUID, at spot: PaletteSpot) {
        var list = places(at: spot)
        list.removeAll { $0.id == id }
        keep(list, at: spot)
    }

    /// Moves the place `id` to where `target` is — last, when `target` is nil. False when it is
    /// already there.
    @discardableResult
    public func move(_ id: UUID, to target: UUID?, at spot: PaletteSpot) -> Bool {
        var list = places(at: spot)
        guard let from = list.firstIndex(where: { $0.id == id }) else { return false }
        let to: Int
        if let target {
            guard target != id, let index = list.firstIndex(where: { $0.id == target }) else { return false }
            to = index
        } else {
            to = list.count - 1
        }
        guard to != from else { return false }
        list.insert(list.remove(at: from), at: to)
        keep(list, at: spot)
        return true
    }

    /// The spot back to what it offered at first.
    public func restoreDefaults(at spot: PaletteSpot) {
        settings.restoreDefaultItems(at: spot.spot)
        read()
    }

    private func keep(_ list: [PalettePlace], at spot: PaletteSpot) {
        settings.setItems(list.map(\.item), at: spot.spot)
        if places[spot] != list { places[spot] = list }
    }

    private func read() {
        isReading = true
        defer { isReading = false }
        if isEnabled != settings.isEnabled { isEnabled = settings.isEnabled }
        for spot in PaletteSpot.allCases {
            let kept = settings.items(at: spot.spot).map(PalettePlace.init)
            if places[spot] != kept { places[spot] = kept }
        }
    }
}
