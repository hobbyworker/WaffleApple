//
//  GridSelectionView.swift
//  Waffle — Views / Panel
//
//  A grid you pick an area on — press a cell, or drag across several. The panel and the
//  layout editor share it. `GridThumbnail` is the still picture of an area for lists.
//

import Presentation
import SwiftUI

struct GridSelectionView: View {
    let grid: GridDimensions
    @Binding var selection: CellArea?
    /// The work area this grid stands for, in screen points. Nil: no particular screen.
    var workArea: CGSize?
    var margins: PlacementMargins = .none
    /// A press starts a drag — once per drag, before its first step.
    var onDragStart: () -> Void = {}
    var onChange: (CellArea?) -> Void = { _ in }
    var onCommit: (CellArea) -> Void = { _ in }
    /// Called before each step of a drag. Key events stop arriving while the mouse button
    /// is down on the panel, so the panel uses this to keep them coming and let Esc through.
    var beforeDragStep: () -> Void = {}

    @State private var isDragging = false

    var body: some View {
        GeometryReader { geometry in
            let picture = GridPicture(grid: grid, viewSize: geometry.size, workArea: workArea, margins: margins)
            Canvas { context, size in
                // The work area — the screen minus its menu bar and Dock.
                let guide = Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 0.5, dy: 0.5),
                                 cornerRadius: 4)
                context.fill(guide, with: .color(Color.primary.opacity(0.05)))
                var cells = context
                cells.clip(to: guide)
                for row in 0..<grid.rows {
                    for column in 0..<grid.columns {
                        let rect = picture.rect(column: column, row: row)
                        cells.fill(Path(rect), with: .color(Color.primary.opacity(0.10)))
                        // Inset: meeting cells show one even line, and nothing pokes out.
                        cells.stroke(Path(rect.insetBy(dx: 0.25, dy: 0.25)),
                                     with: .color(Color.primary.opacity(0.16)), lineWidth: 0.5)
                    }
                }
                if let selection {
                    // One piece, gaps inside it swallowed — the window's own frame.
                    cells.fill(Path(picture.rect(of: selection)), with: .color(Color.accentColor))
                }
                context.stroke(guide, with: .color(Color.primary.opacity(0.32)), lineWidth: 1)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    // Every step and the release are handed on; whether a drag still counts — Esc
                    // may have dropped it — is for whoever is told.
                    .onChanged { value in
                        if !isDragging {
                            isDragging = true
                            onDragStart()
                        }
                        beforeDragStep()
                        let area = picture.area(from: value.startLocation, to: value.location)
                        if area != selection {
                            selection = area
                            onChange(area)
                        }
                    }
                    .onEnded { value in
                        isDragging = false
                        beforeDragStep()
                        let area = picture.area(from: value.startLocation, to: value.location)
                        selection = area
                        onCommit(area)
                    }
            )
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Grid"))
    }
}

struct GridThumbnail: View {
    let grid: GridDimensions
    let area: CellArea
    /// A selected row in a focused list is filled with the accent colour — the cells' own.
    /// There the cells turn white, as the row's text and symbols do.
    @Environment(\.backgroundProminence) private var backgroundProminence

    var body: some View {
        let onAccent = backgroundProminence == .increased
        let filled = onAccent ? Color.white : Color.accentColor
        let empty = onAccent ? Color.white.opacity(0.3) : Color.primary.opacity(0.15)
        Canvas { context, size in
            let spacing: CGFloat = 1.5
            let columns = CGFloat(grid.columns), rows = CGFloat(grid.rows)
            let width = (size.width - spacing * (columns - 1)) / columns
            let height = (size.height - spacing * (rows - 1)) / rows
            for row in 0..<grid.rows {
                for column in 0..<grid.columns {
                    let rect = CGRect(x: CGFloat(column) * (width + spacing),
                                      y: CGFloat(row) * (height + spacing),
                                      width: width, height: height)
                    let inside = area.contains(column: column, row: row)
                    context.fill(Path(roundedRect: rect, cornerRadius: 1),
                                 with: .color(inside ? filled : empty))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
