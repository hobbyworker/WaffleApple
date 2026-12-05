//
//  Records.swift
//  WaffleKit — DataLayer
//
//  The saved layouts and the corner palette's places as JSON — the form earlier versions wrote,
//  key for key. The Domain's values know nothing of it: they are made from these, through their
//  own initializers, so a stored value out of range comes back inside it. Read as the Windows
//  edition reads the same form: a whole number written with a fraction rounds, a layout's missing
//  name or switch and a place's missing id mean what the Domain says (`LayoutShortcut.kept`,
//  `ScreenSpot.keptItems`), and a layout whose id, grid or area can't be read, or a place whose
//  grid or area can't be, is left out of its list — which then says that something in it couldn't
//  be read (`KeptList`).
//

import Domain
import Foundation

struct GridSizeRecord: Codable {
    let columns: Int
    let rows: Int

    init(_ size: GridSize) {
        columns = size.columns
        rows = size.rows
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        columns = try container.decodeWhole(.columns)
        rows = try container.decodeWhole(.rows)
    }

    var size: GridSize { GridSize(columns: columns, rows: rows) }
}

struct GridAreaRecord: Codable {
    let column: Int
    let row: Int
    let columnSpan: Int
    let rowSpan: Int

    init(_ area: GridArea) {
        column = area.column
        row = area.row
        columnSpan = area.columnSpan
        rowSpan = area.rowSpan
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        column = try container.decodeWhole(.column)
        row = try container.decodeWhole(.row)
        columnSpan = try container.decodeWhole(.columnSpan)
        rowSpan = try container.decodeWhole(.rowSpan)
    }

    var area: GridArea { GridArea(column: column, row: row, columnSpan: columnSpan, rowSpan: rowSpan) }
}

struct LayoutShortcutRecord: Codable {
    let id: UUID
    let name: String?
    let grid: GridSizeRecord
    let area: GridAreaRecord
    let isEnabled: Bool?
    let isGlobal: Bool?

    init(_ layout: LayoutShortcut) {
        id = layout.id
        name = layout.name
        grid = GridSizeRecord(layout.grid)
        area = GridAreaRecord(layout.area)
        isEnabled = layout.isEnabled
        isGlobal = layout.isGlobal
    }

    /// The id, the grid and the area have to be there. A name or a switch that is missing, or of another kind, is
    /// read as none.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try? container.decodeIfPresent(String.self, forKey: .name)
        grid = try container.decode(GridSizeRecord.self, forKey: .grid)
        area = try container.decode(GridAreaRecord.self, forKey: .area)
        isEnabled = try? container.decodeIfPresent(Bool.self, forKey: .isEnabled)
        isGlobal = try? container.decodeIfPresent(Bool.self, forKey: .isGlobal)
    }

    var layout: LayoutShortcut {
        LayoutShortcut.kept(id: id, name: name, grid: grid.size, area: area.area, isEnabled: isEnabled, isGlobal: isGlobal)
    }
}

struct CornerPaletteItemRecord: Codable {
    let id: UUID?
    let grid: GridSizeRecord
    let area: GridAreaRecord

    init(_ item: CornerPaletteItem) {
        id = item.id
        grid = GridSizeRecord(item.grid)
        area = GridAreaRecord(item.area)
    }

    /// The grid and the area have to be there; an id that is missing, or can't be read, is none.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try? container.decodeIfPresent(UUID.self, forKey: .id)
        grid = try container.decode(GridSizeRecord.self, forKey: .grid)
        area = try container.decode(GridAreaRecord.self, forKey: .area)
    }

    /// The place as it was kept — what its missing id means is the Domain's (`ScreenSpot.keptItems`).
    var place: (id: UUID?, grid: GridSize, area: GridArea) { (id, grid.size, area.area) }
}

/// One element of a list, read on its own: one that can't be read is left out and the rest stay.
struct Lossy<Wrapped: Decodable>: Decodable {
    let value: Wrapped?

    init(from decoder: any Decoder) throws {
        value = try? Wrapped(from: decoder)
    }
}

extension KeyedDecodingContainer {
    /// A whole number. One written with a fraction rounds to the nearest, a tie to the even one.
    func decodeWhole(_ key: Key) throws -> Int {
        if let whole = try? decode(Int.self, forKey: key) { return whole }
        let real = try decode(Double.self, forKey: key).rounded(.toNearestOrEven)
        guard let whole = Int(exactly: real) else {
            throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "not a whole number")
        }
        return whole
    }
}
