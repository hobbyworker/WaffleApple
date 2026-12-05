//
//  Values.swift
//  WaffleKit — Presentation
//
//  What the screens draw and edit, as the screens see it. The screens don't import the
//  Domain: a grid, an area of it, the margins, a spot, a place and a layout come to them as
//  these, and go back to the Domain through them. Each takes its Domain value apart and puts
//  it back together, so the rules — clamping, the default places — stay the Domain's.
//

import CoreGraphics
import Domain
import Foundation

/// Columns × rows, as the screens show and change them (Domain's `GridSize`) — clamped
/// to `range` the same way.
public struct GridDimensions: Hashable, Sendable {
    /// 1…12.
    public static let range = GridSize.range

    /// The nearest count within `range`.
    public static func clamp(_ value: Int) -> Int {
        GridSize.clamp(value)
    }

    public let columns: Int
    public let rows: Int

    public init(columns: Int, rows: Int) {
        self.init(GridSize(columns: columns, rows: rows))
    }

    init(_ size: GridSize) {
        columns = size.columns
        rows = size.rows
    }

    var size: GridSize { GridSize(columns: columns, rows: rows) }

    /// The whole grid, as one area.
    public var everything: CellArea { CellArea(size.everything) }
}

/// A rectangle of cells — its top-left cell and how many columns and rows it spans — as the
/// screens show and pick it (Domain's `GridArea`).
public struct CellArea: Hashable, Sendable {
    public let column: Int
    public let row: Int
    public let columnSpan: Int
    public let rowSpan: Int

    public init(column: Int, row: Int, columnSpan: Int, rowSpan: Int) {
        self.init(GridArea(column: column, row: row, columnSpan: columnSpan, rowSpan: rowSpan))
    }

    init(_ area: GridArea) {
        column = area.column
        row = area.row
        columnSpan = area.columnSpan
        rowSpan = area.rowSpan
    }

    var area: GridArea { GridArea(column: column, row: row, columnSpan: columnSpan, rowSpan: rowSpan) }

    public func contains(column: Int, row: Int) -> Bool {
        area.contains(GridCell(column: column, row: row))
    }
}

/// The space every placement keeps free, in points — at the screen's edges and between
/// windows — as the grid panel draws it into its grid (Domain's `GridMargins`).
public struct PlacementMargins: Hashable, Sendable {
    public let top: CGFloat
    public let left: CGFloat
    public let bottom: CGFloat
    public let right: CGFloat
    public let horizontalGap: CGFloat
    public let verticalGap: CGFloat

    public static let none = PlacementMargins(GridMargins.none)

    init(_ margins: GridMargins) {
        top = margins.top
        left = margins.left
        bottom = margins.bottom
        right = margins.right
        horizontalGap = margins.horizontalGap
        verticalGap = margins.verticalGap
    }

    var margins: GridMargins {
        GridMargins(top: top, left: left, bottom: bottom, right: right,
                    horizontalGap: horizontalGap, verticalGap: verticalGap)
    }
}

/// A spot on a screen's border where Corner opens, as Settings ▸ Corner shows it (Domain's
/// `ScreenSpot`). `init(_:)` switches over every spot, so a new one doesn't compile until it
/// has a case here.
public enum PaletteSpot: String, CaseIterable, Identifiable, Sendable {
    case topLeft, top, topRight, left, right, bottomLeft, bottomRight

    init(_ spot: ScreenSpot) {
        switch spot {
        case .topLeft: self = .topLeft
        case .top: self = .top
        case .topRight: self = .topRight
        case .left: self = .left
        case .right: self = .right
        case .bottomLeft: self = .bottomLeft
        case .bottomRight: self = .bottomRight
        }
    }

    var spot: ScreenSpot {
        switch self {
        case .topLeft: .topLeft
        case .top: .top
        case .topRight: .topRight
        case .left: .left
        case .right: .right
        case .bottomLeft: .bottomLeft
        case .bottomRight: .bottomRight
        }
    }

    public var id: String { rawValue }

    public var isCorner: Bool { spot.isCorner }
    /// On the menu-bar side: the top corners and the top edge.
    public var isTop: Bool { spot.isTop }
    /// On the left side: the left corners and the left edge.
    public var isLeft: Bool { spot.isLeft }
    /// On the right side: the right corners and the right edge.
    public var isRight: Bool { spot.isRight }

    /// Whether holding here with `places` opens anything — not when there are none, nor when
    /// all there is is what macOS tiling gives here anyway.
    public func opens(_ places: [PalettePlace]) -> Bool {
        CornerPalette.opens(places.map(\.item), at: spot)
    }
}

/// One place a spot offers — an area of a grid of its own — as Settings ▸ Corner shows and
/// edits it, and as the palette draws it (Domain's `CornerPaletteItem`).
public struct PalettePlace: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var grid: GridDimensions
    public var area: CellArea

    public init(id: UUID, grid: GridDimensions, area: CellArea) {
        self.init(CornerPaletteItem(id: id, grid: grid.size, area: area.area))
    }

    init(_ item: CornerPaletteItem) {
        id = item.id
        grid = GridDimensions(item.grid)
        area = CellArea(item.area)
    }

    var item: CornerPaletteItem { CornerPaletteItem(id: id, grid: grid.size, area: area.area) }
}

/// A saved layout, as Settings ▸ Shortcuts lists and edits it (Domain's `LayoutShortcut`).
/// Its keys are kept apart — `LayoutShortcutStore`.
public struct LayoutItem: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    /// The grid the area was drawn on — changing the panel's grid must not reshape it.
    public var grid: GridDimensions
    public var area: CellArea
    public var isEnabled: Bool
    /// Global shortcuts work anywhere; the others only while the grid panel has focus.
    public var isGlobal: Bool

    public init(id: UUID, name: String, grid: GridDimensions, area: CellArea, isEnabled: Bool, isGlobal: Bool) {
        self.id = id
        self.name = name
        self.grid = grid
        self.area = area
        self.isEnabled = isEnabled
        self.isGlobal = isGlobal
    }

    init(_ layout: LayoutShortcut) {
        self.init(id: layout.id, name: layout.name, grid: GridDimensions(layout.grid), area: CellArea(layout.area),
                  isEnabled: layout.isEnabled, isGlobal: layout.isGlobal)
    }

    var layout: LayoutShortcut {
        LayoutShortcut(id: id, name: name, grid: grid.size, area: area.area, isEnabled: isEnabled, isGlobal: isGlobal)
    }
}

/// A key combination, as the recorders take it and the rows show it (Domain's `Hotkey`) — macOS's
/// key code and hotkey modifiers, handed on unread.
public struct ShortcutKeys: Hashable, Sendable {
    public let keyCode: Int
    public let modifiers: Int

    public init(keyCode: Int, modifiers: Int) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    init(_ hotkey: Hotkey) {
        self.init(keyCode: hotkey.keyCode, modifiers: hotkey.modifiers)
    }

    var hotkey: Hotkey { Hotkey(keyCode: keyCode, modifiers: modifiers) }
}

/// Why a recorder won't take a combination — who has it already (Domain's `ShortcutConflict`): the
/// grid panel's shortcut, another layout by its name, or macOS or another app. The screen says it in
/// words.
public enum ShortcutProblem: Hashable, Sendable {
    case gridPanel
    case layout(name: String)
    /// macOS's own shortcuts, or another app.
    case otherApp

    init(_ conflict: ShortcutConflict) {
        switch conflict {
        case .gridPanel: self = .gridPanel
        case .layout(let name): self = .layout(name: name)
        case .otherApp: self = .otherApp
        }
    }
}

/// An app's icon as pixels, as the panel's header draws it (Domain's `AppIcon`): RGBA, 8 bits
/// each, premultiplied, in sRGB, top row first.
public struct AppIconImage: Hashable, Sendable {
    public let width: Int
    public let height: Int
    public let pixels: [UInt8]

    init(_ icon: AppIcon) {
        width = icon.width
        height = icon.height
        pixels = icon.pixels
    }
}

/// Light, dark or the system's, as Settings ▸ UI offers it (Domain's `Appearance`). The screens turn
/// it into SwiftUI's colour scheme and AppKit's appearance.
public enum AppearanceMode: CaseIterable, Identifiable, Sendable {
    case system, light, dark

    public var id: Self { self }

    init(_ appearance: Appearance) {
        switch appearance {
        case .system: self = .system
        case .light: self = .light
        case .dark: self = .dark
        }
    }

    var appearance: Appearance {
        switch self {
        case .system: .system
        case .light: .light
        case .dark: .dark
        }
    }
}

/// A frame the screens get in window space, in AppKit's space instead — what they place their own windows with. The
/// primary display's height is theirs to read (`NSScreen`); the flip is the Domain's (`ScreenSpace`), the same one
/// the screens' facts came through.
public enum AppKitFrame {
    public static func of(_ frame: CGRect, primaryHeight: CGFloat) -> CGRect {
        ScreenSpace.flipped(frame, primaryHeight: primaryHeight)
    }
}
