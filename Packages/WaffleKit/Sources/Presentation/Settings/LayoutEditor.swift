//
//  LayoutEditor.swift
//  WaffleKit — Presentation / Settings
//
//  One layout shortcut being made or changed in Settings ▸ Shortcuts: the draft, the area, whether it
//  can be saved, and the keys recorded for it. The keys go to a scratch slot while the editor is open
//  and to the layout only on Save; Cancel throws them away.
//

import Foundation
import Observation

@MainActor
@Observable
public final class LayoutEditor: Identifiable {
    public nonisolated let id: UUID
    /// A layout that isn't kept yet — its area starts unchosen.
    public let isNew: Bool
    public var name: String
    public private(set) var grid: GridDimensions
    /// The area dragged across the grid; none until one is chosen, and none again when the grid changes.
    public var area: CellArea?
    public var isEnabled: Bool
    public var isGlobal: Bool

    @ObservationIgnored private let store: LayoutShortcutStore

    init(_ layout: LayoutItem, isNew: Bool, store: LayoutShortcutStore) {
        id = layout.id
        self.isNew = isNew
        name = layout.name
        grid = layout.grid
        area = isNew ? nil : layout.area
        isEnabled = layout.isEnabled
        isGlobal = layout.isGlobal
        self.store = store
    }

    /// A name — what was typed, without the space around it — and an area.
    public var canSave: Bool { store.name(from: name) != nil && area != nil }

    /// What the recorder shows: the keys recorded so far, or the layout's own.
    public var recordedKeys: ShortcutKeys? { store.recordedKeys }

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

    /// The editor came up: recording starts from the layout's own keys.
    public func begin() {
        store.beginRecordingKeys(for: id)
    }

    public func record(_ keys: ShortcutKeys?) {
        store.record(keys)
    }

    /// Why the recorder won't take `keys` — the panel or another layout has them; nil when they are
    /// free for this layout, its own among them.
    public func keysProblem(_ keys: ShortcutKeys) -> ShortcutProblem? {
        store.keysProblem(keys, for: id)
    }

    /// Nothing changes; the recorded keys are thrown away.
    public func cancel() {
        store.discardRecordedKeys()
    }

    /// Keeps the layout — its name without the space around it, its area, the recorded keys — and
    /// returns it; nil when it can't be saved yet.
    @discardableResult
    public func save() -> LayoutItem? {
        guard let area, let name = store.name(from: name) else { return nil }
        let saved = LayoutItem(id: id, name: name, grid: grid, area: area, isEnabled: isEnabled, isGlobal: isGlobal)
        store.keepRecordedKeys(for: id)
        store.save(saved)
        return saved
    }
}
