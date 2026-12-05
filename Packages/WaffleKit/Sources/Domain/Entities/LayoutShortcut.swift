//
//  LayoutShortcut.swift
//  WaffleKit — Domain / Entities
//
//  A saved layout: a name and an area of a grid that a shortcut sends the front window
//  to. The key combination is kept apart (`ShortcutSlot`) — the Domain says only what a
//  layout is. How either is stored is the data layer's.
//

import Foundation

public struct LayoutShortcut: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    /// The grid the area was drawn on — changing the panel's grid must not reshape it.
    public var grid: GridSize
    public var area: GridArea
    public var isEnabled: Bool
    /// Global shortcuts work anywhere; the others only while the grid panel has focus.
    public var isGlobal: Bool

    public init(id: UUID, name: String, grid: GridSize, area: GridArea, isEnabled: Bool, isGlobal: Bool) {
        self.id = id
        self.name = name
        self.grid = grid
        self.area = area
        self.isEnabled = isEnabled
        self.isGlobal = isGlobal
    }

    /// A kept layout, read back. What was kept without its switches reads as a new layout starts — on and global — and
    /// without a name as none.
    public static func kept(id: UUID, name: String?, grid: GridSize, area: GridArea, isEnabled: Bool?,
                            isGlobal: Bool?) -> LayoutShortcut {
        LayoutShortcut(id: id, name: name ?? "", grid: grid, area: area, isEnabled: isEnabled ?? true,
                       isGlobal: isGlobal ?? true)
    }
}
