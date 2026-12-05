//
//  GridPicture.swift
//  WaffleKit — Presentation / Panel
//
//  The grid as a scale model of the placement: each cell sits where `GridGeometry` would
//  put a window, and drawing and hit-testing share it, so you pick the cell you see.
//

import CoreGraphics
import Domain

public struct GridPicture: Sendable {
    let grid: GridSize
    let viewSize: CGSize
    /// The work area the grid stands for, in screen points.
    let workArea: CGSize
    let margins: GridMargins

    /// `workArea` nil: no particular screen (the layout editor) — the view, no margins.
    public init(grid: GridDimensions, viewSize: CGSize, workArea: CGSize?, margins: PlacementMargins) {
        self.init(grid: grid.size, viewSize: viewSize, workArea: workArea, margins: margins.margins)
    }

    init(grid: GridSize, viewSize: CGSize, workArea: CGSize?, margins: GridMargins) {
        self.grid = grid
        self.viewSize = viewSize
        if let workArea, workArea.width > 0, workArea.height > 0 {
            self.workArea = workArea
            self.margins = margins
        } else {
            self.workArea = viewSize
            self.margins = .none
        }
    }

    private var scaleX: CGFloat { workArea.width > 0 ? viewSize.width / workArea.width : 0 }
    private var scaleY: CGFloat { workArea.height > 0 ? viewSize.height / workArea.height : 0 }

    public func rect(of area: CellArea) -> CGRect {
        rect(of: area.area)
    }

    public func rect(column: Int, row: Int) -> CGRect {
        rect(of: GridCell(column: column, row: row))
    }

    /// What a drag from `start` to `end` marks out: the cells under the two points, and
    /// every cell between them.
    public func area(from start: CGPoint, to end: CGPoint) -> CellArea {
        CellArea(GridArea.spanning(cell(at: start), cell(at: end)))
    }

    func rect(of area: GridArea) -> CGRect {
        let frame = GridGeometry.frame(for: area, in: grid, on: CGRect(origin: .zero, size: workArea),
                                       margins: margins)
        return CGRect(x: frame.minX * scaleX, y: frame.minY * scaleY,
                      width: frame.width * scaleX, height: frame.height * scaleY)
    }

    func rect(of cell: GridCell) -> CGRect {
        rect(of: GridArea(column: cell.column, row: cell.row, columnSpan: 1, rowSpan: 1))
    }

    /// The cell under a view point — the Domain's, at scale: a point in a gap belongs to the cell
    /// before it, and anything outside to the nearest edge cell, so a drag that leaves keeps extending.
    func cell(at point: CGPoint) -> GridCell {
        guard scaleX > 0, scaleY > 0 else { return GridCell(column: 0, row: 0) }
        return GridGeometry.cell(at: CGPoint(x: point.x / scaleX, y: point.y / scaleY), in: grid,
                                 on: CGRect(origin: .zero, size: workArea), margins: margins)
    }
}
