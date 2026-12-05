//
//  PlaceEditor.swift
//  WaffleKit — Presentation / Settings
//
//  One place of a corner spot being made or changed in Settings ▸ Corner: its grid, the area on it,
//  whether it can be saved, and where Save puts it. Nothing is kept until Save; Cancel leaves the
//  spot's list as it was.
//

import Foundation
import Observation

@MainActor
@Observable
public final class PlaceEditor: Identifiable {
    public nonisolated let id: UUID
    /// A place that isn't kept yet — its area starts unchosen.
    public let isNew: Bool
    public private(set) var grid: GridDimensions
    /// The area dragged across the grid; none until one is chosen, and none again when the grid changes.
    public var area: CellArea?

    @ObservationIgnored private let spot: PaletteSpot
    @ObservationIgnored private let settings: CornerPaletteSettingsViewModel

    init(_ place: PalettePlace, isNew: Bool, spot: PaletteSpot, settings: CornerPaletteSettingsViewModel) {
        id = place.id
        self.isNew = isNew
        grid = place.grid
        area = isNew ? nil : place.area
        self.spot = spot
        self.settings = settings
    }

    /// Save waits for an area.
    public var canSave: Bool { area != nil }

    /// The grid's columns or rows. A different grid makes the chosen area meaningless, so it goes.
    public func setColumns(_ columns: Int) {
        setGrid(GridDimensions(columns: columns, rows: grid.rows))
    }

    public func setRows(_ rows: Int) {
        setGrid(GridDimensions(columns: grid.columns, rows: rows))
    }

    private func setGrid(_ new: GridDimensions) {
        guard new != grid else { return }
        grid = new
        area = nil
    }

    /// Keeps the place in its spot's list — where it was, or last when it is new — and returns it;
    /// nil when it can't be saved yet.
    @discardableResult
    public func save() -> PalettePlace? {
        guard let area else { return nil }
        let place = PalettePlace(id: id, grid: grid, area: area)
        settings.save(place, at: spot)
        return place
    }
}
