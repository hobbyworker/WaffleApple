//
//  CornerPalette.swift
//  WaffleKit — Domain / Entities
//
//  Holding a dragged window at a spot on the screen's border — a corner, or the middle of
//  the left, right or top edge, the places macOS tiles at — opens out the places it can
//  go. Each spot offers its own list of grid areas, in its own order.
//

import CoreGraphics
import Foundation

/// Where on a screen's border the palette opens, in the top-left space (`top` is the
/// menu-bar side): the four corners, and the middle of the left, right and top edges.
/// The bottom edge has none — macOS tiles nothing there either.
public enum ScreenSpot: CaseIterable, Sendable {
    case topLeft, top, topRight, left, right, bottomLeft, bottomRight

    public var isCorner: Bool { self == .topLeft || self == .topRight || self == .bottomLeft || self == .bottomRight }
    /// On the menu-bar side: the top corners and the top edge.
    public var isTop: Bool { self == .topLeft || self == .top || self == .topRight }
    /// On the left side: the left corners and the left edge.
    public var isLeft: Bool { self == .topLeft || self == .left || self == .bottomLeft }
    /// On the right side: the right corners and the right edge.
    public var isRight: Bool { self == .topRight || self == .right || self == .bottomRight }

    /// What macOS tiling gives a window let go here, as a place with the id `id`: a quarter at a
    /// corner, a half at the left or right edge, the whole work area at the top edge.
    public func systemTile(id: UUID) -> CornerPaletteItem {
        switch self {
        case .top:
            let whole = GridSize(columns: 1, rows: 1)
            return CornerPaletteItem(id: id, grid: whole, area: whole.everything)
        case .left, .right:
            return CornerPaletteItem(id: id, grid: GridSize(columns: 2, rows: 1),
                                     area: GridArea(column: isLeft ? 0 : 1, row: 0, columnSpan: 1, rowSpan: 1))
        default:
            return CornerPaletteItem(id: id, grid: GridSize(columns: 2, rows: 2),
                                     area: GridArea(column: isLeft ? 0 : 1, row: isTop ? 0 : 1, columnSpan: 1, rowSpan: 1))
        }
    }

    /// What the spot offers until the user changes it, each on the plainest grid that draws
    /// it. A corner: its quarter (2 × 2), the half along the top or bottom edge (1 × 2), the
    /// half along its side (2 × 1), the whole work area (1 × 1). The left or right edge: its
    /// half (2 × 1) and its third (3 × 1). The top edge: the whole work area and the top half.
    /// Each has a fixed id of its own (`defaultID(_:)`), so the list reads the same every time
    /// and a place picked from it is found again when it is saved.
    public func defaultItems() -> [CornerPaletteItem] {
        switch self {
        case .left, .right:
            let thirds = GridSize(columns: 3, rows: 1)
            return [systemTile(id: defaultID(0)),
                    CornerPaletteItem(id: defaultID(1), grid: thirds,
                                      area: GridArea(column: isLeft ? 0 : 2, row: 0, columnSpan: 1, rowSpan: 1))]
        case .top:
            let halves = GridSize(columns: 1, rows: 2)
            return [systemTile(id: defaultID(0)),
                    CornerPaletteItem(id: defaultID(1), grid: halves,
                                      area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1))]
        default:
            let rows = GridSize(columns: 1, rows: 2), columns = GridSize(columns: 2, rows: 1)
            let whole = GridSize(columns: 1, rows: 1)
            return [systemTile(id: defaultID(0)),
                    CornerPaletteItem(id: defaultID(1), grid: rows,
                                      area: GridArea(column: 0, row: isTop ? 0 : 1, columnSpan: 1, rowSpan: 1)),
                    CornerPaletteItem(id: defaultID(2), grid: columns,
                                      area: GridArea(column: isLeft ? 0 : 1, row: 0, columnSpan: 1, rowSpan: 1)),
                    CornerPaletteItem(id: defaultID(3), grid: whole, area: whole.everything)]
        }
    }

    /// The places the spot keeps, read back in their order — as they were kept, an id only where
    /// one was. One kept without an id takes the id of its turn here (`keptID(_:)`), or a later
    /// turn's when a place in the list has that one already: the list reads the same every time,
    /// so a place picked from it is found again when it is saved, and the save keeps the id with it.
    public func keptItems(_ kept: [(id: UUID?, grid: GridSize, area: GridArea)]) -> [CornerPaletteItem] {
        var taken = Set(kept.compactMap { $0.id })
        var items: [CornerPaletteItem] = []
        for (turn, place) in kept.enumerated() {
            var id = place.id ?? keptID(turn)
            if place.id == nil {
                var next = turn
                while taken.contains(id) {
                    next += 1
                    id = keptID(next)
                }
                taken.insert(id)
            }
            items.append(CornerPaletteItem(id: id, grid: place.grid, area: place.area))
        }
        return items
    }

    /// The id of the spot's `index`-th default place, the same in both editions:
    /// `D0000000-0000-4000-8000-00000000SSII` — `SS` the spot's number, `II` the place's.
    private func defaultID(_ index: UInt8) -> UUID {
        UUID(uuid: (0xD0, 0, 0, 0, 0, 0, 0x40, 0, 0x80, 0, 0, 0, 0, 0, number, index))
    }

    /// The id a place kept here without one takes at `turn`, the same in both editions:
    /// `E0000000-0000-4000-8000-00SSTTTTTTTT` — `SS` the spot's number, `TTTTTTTT` the turn.
    private func keptID(_ turn: Int) -> UUID {
        let turn = UInt32(truncatingIfNeeded: turn)
        return UUID(uuid: (0xE0, 0, 0, 0, 0, 0, 0x40, 0, 0x80, 0, 0, number,
                           UInt8(truncatingIfNeeded: turn >> 24), UInt8(truncatingIfNeeded: turn >> 16),
                           UInt8(truncatingIfNeeded: turn >> 8), UInt8(truncatingIfNeeded: turn)))
    }

    /// The spot's number in the ids of its places, the same in both editions.
    private var number: UInt8 {
        switch self {
        case .topLeft: 0
        case .top: 1
        case .topRight: 2
        case .left: 3
        case .right: 4
        case .bottomLeft: 5
        case .bottomRight: 6
        }
    }
}

/// One place a spot offers: an area of a grid of its own, as a layout shortcut has.
public struct CornerPaletteItem: Identifiable, Hashable, Sendable {
    public var id: UUID
    public var grid: GridSize
    public var area: GridArea

    public init(id: UUID, grid: GridSize, area: GridArea) {
        self.id = id
        self.grid = grid
        self.area = area
    }

    /// Whether this covers the same part of the work area as `other`, whatever the grids.
    public func covers(sameAreaAs other: CornerPaletteItem) -> Bool {
        area.column * other.grid.columns == other.area.column * grid.columns
            && area.columnSpan * other.grid.columns == other.area.columnSpan * grid.columns
            && area.row * other.grid.rows == other.area.row * grid.rows
            && area.rowSpan * other.grid.rows == other.area.rowSpan * grid.rows
    }
}

/// A spot, and the screen it is on.
public struct SpotOnScreen: Hashable, Sendable {
    public let spot: ScreenSpot
    public let screen: DisplayScreen

    public init(spot: ScreenSpot, screen: DisplayScreen) {
        self.spot = spot
        self.screen = screen
    }
}

public enum CornerPalette {
    /// How close to a corner of the work area, along both edges, the pointer has to be.
    public static let reach: CGFloat = 24
    /// How close to the left, right or top edge the pointer has to be for that edge —
    /// up against it, so a window dragged along an edge doesn't set it off.
    public static let edgeReach: CGFloat = 6

    /// Whether holding at `spot` opens anything. Not when it offers nothing, and not when
    /// all it offers is what macOS tiling gives there anyway.
    public static func opens(_ items: [CornerPaletteItem], at spot: ScreenSpot) -> Bool {
        !(items.isEmpty || (items.count == 1 && items[0].covers(sameAreaAs: spot.systemTile(id: items[0].id))))
    }

    /// The spot macOS's tiling preview stands for, by the part of the work area it covers:
    /// a quarter is a corner, a side half the left or right edge, the whole the top. Only
    /// where it sits counts, not its size — the same whatever the margins or the scale.
    public static func spot(forPreview frame: CGRect, among screens: [DisplayScreen]) -> SpotOnScreen? {
        let centre = CGPoint(x: frame.midX, y: frame.midY)
        guard let screen = screens.first(where: { $0.frame.contains(centre) }) else { return nil }
        let area = screen.workArea
        let x = (centre.x - area.minX) / max(area.width, 1)
        let y = (centre.y - area.minY) / max(area.height, 1)
        let column = x < 0.4 ? 0 : x > 0.6 ? 2 : 1
        let row = y < 0.4 ? 0 : y > 0.6 ? 2 : 1
        let spot: ScreenSpot? = switch (row, column) {
        case (0, 0): .topLeft
        case (0, 2): .topRight
        case (2, 0): .bottomLeft
        case (2, 2): .bottomRight
        case (_, 0): .left
        case (_, 2): .right
        case (0, 1), (1, 1): .top
        default: nil
        }
        return spot.map { SpotOnScreen(spot: $0, screen: screen) }
    }

    /// The spot `point` is at, if any — for where macOS doesn't tile, and there is no preview
    /// to follow. A corner: within `reach` of a corner of the screen's work area, or past it
    /// toward the screen's edge — on the menu bar or the Dock as much as just inside them.
    /// Elsewhere along the left, right or top edge: within `edgeReach` of it, or past it.
    /// Every display has all of them, also where another display carries on past an edge.
    public static func spot(at point: CGPoint, among screens: [DisplayScreen], reach: CGFloat = reach,
                            edgeReach: CGFloat = edgeReach) -> SpotOnScreen? {
        // On a shared edge the point belongs to the display it is in. The pointer can also
        // sit on a far edge itself (maxX, maxY), which `contains` leaves out.
        guard let screen = screens.first(where: { $0.frame.contains(point) })
                ?? screens.first(where: { $0.frame.insetBy(dx: -1, dy: -1).contains(point) })
        else { return nil }
        let area = screen.workArea
        let left = point.x <= area.minX + reach, right = point.x >= area.maxX - reach
        let top = point.y <= area.minY + reach, bottom = point.y >= area.maxY - reach
        if left != right, top != bottom {
            return SpotOnScreen(spot: top ? (left ? .topLeft : .topRight) : (left ? .bottomLeft : .bottomRight),
                                screen: screen)
        }
        if point.y <= area.minY + edgeReach { return SpotOnScreen(spot: .top, screen: screen) }
        if point.x <= area.minX + edgeReach { return SpotOnScreen(spot: .left, screen: screen) }
        if point.x >= area.maxX - edgeReach { return SpotOnScreen(spot: .right, screen: screen) }
        return nil
    }
}
