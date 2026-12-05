//
//  Grid.swift
//  WaffleKit — Domain / Entities
//
//  The grid a screen is divided into, a cell in it, and an "area" of cells. Row 0 is the TOP row.
//  And the arithmetic from cells to a window frame and back (`GridGeometry`).
//

import CoreGraphics

/// Columns × rows, clamped to `range` so a bad stored value can't make a zero-width cell.
public struct GridSize: Hashable, Sendable {
    /// 12 splits into halves, thirds, quarters and sixths; 1 column is a real choice.
    public static let range = 1...12

    public let columns: Int
    public let rows: Int

    public init(columns: Int, rows: Int) {
        self.columns = Self.clamp(columns)
        self.rows = Self.clamp(rows)
    }

    public static func clamp(_ value: Int) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }

    public var everything: GridArea { GridArea(column: 0, row: 0, columnSpan: columns, rowSpan: rows) }
}

public struct GridCell: Hashable, Sendable {
    public let column: Int
    public let row: Int

    public init(column: Int, row: Int) {
        self.column = column
        self.row = row
    }
}

/// A rectangle of cells: its TOP-LEFT cell plus how many columns and rows it spans — one at least.
public struct GridArea: Hashable, Sendable {
    public let column: Int
    public let row: Int
    public let columnSpan: Int
    public let rowSpan: Int

    public init(column: Int, row: Int, columnSpan: Int, rowSpan: Int) {
        self.column = column
        self.row = row
        self.columnSpan = max(1, columnSpan)
        self.rowSpan = max(1, rowSpan)
    }

    public static func spanning(_ a: GridCell, _ b: GridCell) -> GridArea {
        GridArea(column: min(a.column, b.column),
                 row: min(a.row, b.row),
                 columnSpan: abs(a.column - b.column) + 1,
                 rowSpan: abs(a.row - b.row) + 1)
    }

    public func contains(_ cell: GridCell) -> Bool {
        (column..<(column + columnSpan)).contains(cell.column)
            && (row..<(row + rowSpan)).contains(cell.row)
    }

    public func clamped(to grid: GridSize) -> GridArea? {
        let left = max(column, 0), top = max(row, 0)
        let right = min(column + columnSpan, grid.columns)
        let bottom = min(row + rowSpan, grid.rows)
        guard right > left, bottom > top else { return nil }
        return GridArea(column: left, row: top, columnSpan: right - left, rowSpan: bottom - top)
    }
}

/// Space kept free, in points: `top`…`right` at the screen's edges, the gaps between neighbours.
public struct GridMargins: Hashable, Sendable {
    public var top: CGFloat
    public var left: CGFloat
    public var bottom: CGFloat
    public var right: CGFloat
    public var horizontalGap: CGFloat
    public var verticalGap: CGFloat

    public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat,
                horizontalGap: CGFloat, verticalGap: CGFloat) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
        self.horizontalGap = horizontalGap
        self.verticalGap = verticalGap
    }

    public static let none = GridMargins(top: 0, left: 0, bottom: 0, right: 0, horizontalGap: 0, verticalGap: 0)
}

/// Cells → a window frame, and back: the cell a point is in. Every placement goes through this
/// one piece of arithmetic, and a grid drawn to scale picks its cells with the same.
public enum GridGeometry {
    /// The frame a window takes filling `area` of `grid` over `workArea`, in the same
    /// top-left space. An area spanning several cells swallows the gaps inside it.
    public static func frame(for area: GridArea, in grid: GridSize, on workArea: CGRect,
                             margins: GridMargins) -> CGRect {
        let usable = CGRect(
            x: workArea.minX + margins.left,
            y: workArea.minY + margins.top,
            width: max(0, workArea.width - margins.left - margins.right),
            height: max(0, workArea.height - margins.top - margins.bottom))

        let columns = CGFloat(grid.columns), rows = CGFloat(grid.rows)
        let cellWidth = max(0, (usable.width - (columns - 1) * margins.horizontalGap) / columns)
        let cellHeight = max(0, (usable.height - (rows - 1) * margins.verticalGap) / rows)

        // Where column / row `i` begins. Both sides of a boundary come from this one
        // expression, so neighbours round alike — tiling leaves no 1-pt seam or overlap.
        func columnStart(_ i: Int) -> CGFloat {
            usable.minX + CGFloat(i) * (cellWidth + margins.horizontalGap)
        }
        func rowStart(_ i: Int) -> CGFloat {
            usable.minY + CGFloat(i) * (cellHeight + margins.verticalGap)
        }

        let minX = snap(columnStart(area.column))
        let maxX = snap(columnStart(area.column + area.columnSpan) - margins.horizontalGap)
        let minY = snap(rowStart(area.row))
        let maxY = snap(rowStart(area.row + area.rowSpan) - margins.verticalGap)
        return CGRect(x: minX, y: minY, width: max(0, maxX - minX), height: max(0, maxY - minY))
    }

    /// The cell `point` is in, laid out as `frame(for:in:on:margins:)` lays the cells out. A point
    /// in a gap belongs to the cell before it, and anything outside to the nearest edge cell — so a
    /// drag that leaves the grid keeps extending.
    public static func cell(at point: CGPoint, in grid: GridSize, on workArea: CGRect,
                            margins: GridMargins) -> GridCell {
        let columns = CGFloat(grid.columns), rows = CGFloat(grid.rows)
        let usableWidth = max(0, workArea.width - margins.left - margins.right)
        let usableHeight = max(0, workArea.height - margins.top - margins.bottom)
        let cellWidth = max(0, (usableWidth - (columns - 1) * margins.horizontalGap) / columns)
        let cellHeight = max(0, (usableHeight - (rows - 1) * margins.verticalGap) / rows)

        func index(_ value: CGFloat, from start: CGFloat, step: CGFloat, count: Int) -> Int {
            guard step > 0 else { return 0 }
            return min(max(Int(((value - start) / step).rounded(.down)), 0), count - 1)
        }
        return GridCell(column: index(point.x, from: workArea.minX + margins.left,
                                      step: cellWidth + margins.horizontalGap, count: grid.columns),
                        row: index(point.y, from: workArea.minY + margins.top,
                                   step: cellHeight + margins.verticalGap, count: grid.rows))
    }

    /// Round to the nearest whole point, ties upward. Not `rounded()`, which sends ties
    /// away from zero and so rounds a screen at negative x the other way.
    public static func snap(_ value: CGFloat) -> CGFloat {
        (value + 0.5).rounded(.down)
    }
}
