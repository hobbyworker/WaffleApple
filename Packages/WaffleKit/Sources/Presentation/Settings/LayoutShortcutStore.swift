//
//  LayoutShortcutStore.swift
//  WaffleKit — Presentation / Settings
//
//  Settings ▸ Shortcuts: the saved layouts as the list shows them, and what the list and the
//  editor do to them. What a change means — the keys of a deleted layout, the grid a new one
//  starts on — is the Domain's (`LayoutShortcuts`).
//

import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class LayoutShortcutStore {
    /// The layouts, in the order the list shows them.
    public private(set) var layouts: [LayoutItem] = []
    /// Each layout's keys — kept here, so a row redraws when only its keys changed.
    private var keysByLayout: [UUID: ShortcutKeys] = [:]
    /// The grid panel's own keys, as its recorder shows them; nil: none.
    public private(set) var panelKeys: ShortcutKeys?
    /// What the editor's recorder has recorded so far.
    public private(set) var recordedKeys: ShortcutKeys?

    @ObservationIgnored private let shortcuts: LayoutShortcuts

    public init(shortcuts: LayoutShortcuts) {
        self.shortcuts = shortcuts
        refresh()
        // An import or a reset replaced the kept list — the list shows what is kept now.
        shortcuts.onReload = { [weak self] in self?.refresh() }
    }

    public func layout(id: UUID) -> LayoutItem? {
        shortcuts.layout(id: id).map(LayoutItem.init)
    }

    /// The editor for a new layout — on the grid of the one saved last.
    public func newLayoutEditor() -> LayoutEditor {
        LayoutEditor(newLayout(), isNew: true, store: self)
    }

    /// The editor for the kept layout `id`.
    public func editor(for id: UUID) -> LayoutEditor? {
        layout(id: id).map { LayoutEditor($0, isNew: false, store: self) }
    }

    /// What New… opens the editor with.
    public func newLayout() -> LayoutItem {
        LayoutItem(shortcuts.newLayout())
    }

    /// The name a layout is saved under, from what was typed — nil when nothing is left of it.
    public func name(from typed: String) -> String? {
        LayoutShortcuts.name(from: typed)
    }

    public func save(_ layout: LayoutItem) {
        shortcuts.save(layout.layout)
        refresh()
    }

    public func delete(id: UUID) {
        shortcuts.delete(id: id)
        refresh()
    }

    /// The list's switch — the same flag the editor sets, without opening it.
    public func setEnabled(_ isEnabled: Bool, id: UUID) {
        shortcuts.setEnabled(isEnabled, id: id)
        refresh()
    }

    /// Same meaning as SwiftUI's `move(fromOffsets:toOffset:)`: the destination is an offset in
    /// the list BEFORE the move.
    public func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        shortcuts.move(fromOffsets: source, toOffset: destination)
        refresh()
    }

    // MARK: - Keys

    /// A layout's keys; nil when it has none.
    public func keys(of id: UUID) -> ShortcutKeys? {
        keysByLayout[id]
    }

    /// Why the panel's recorder won't take `keys` — who has them already; nil when they are free for it.
    public func panelKeysProblem(_ keys: ShortcutKeys) -> ShortcutProblem? {
        shortcuts.conflict(for: keys.hotkey, owner: .gridPanel).map(ShortcutProblem.init)
    }

    /// Why the editor of the layout `id` won't take `keys` — who has them already; nil when they are
    /// free for it.
    public func keysProblem(_ keys: ShortcutKeys, for id: UUID) -> ShortcutProblem? {
        shortcuts.conflict(for: keys.hotkey, owner: .layout(id)).map(ShortcutProblem.init)
    }

    /// The panel's recorder recorded `keys` — or none: they are the panel's at once.
    public func setPanelKeys(_ keys: ShortcutKeys?) {
        shortcuts.panelKeys = keys?.hotkey
        refresh()
    }

    /// The editor opens: its recorder starts from the layout's keys.
    public func beginRecordingKeys(for id: UUID) {
        shortcuts.beginRecordingKeys(for: id)
        refresh()
    }

    /// The editor's recorder recorded `keys` — or none. They are the layout's only on Save.
    public func record(_ keys: ShortcutKeys?) {
        shortcuts.record(keys?.hotkey)
        refresh()
    }

    /// Cancel: the recording goes, the layout's keys stay as they were.
    public func discardRecordedKeys() {
        shortcuts.discardRecordedKeys()
        refresh()
    }

    /// Save: the recording becomes the layout's keys.
    public func keepRecordedKeys(for id: UUID) {
        shortcuts.keepRecordedKeys(for: id)
        refresh()
    }

    /// The layouts and the keys as they are now — each assigned only when it changed, so nothing
    /// redraws for nothing.
    private func refresh() {
        let layouts = shortcuts.all.map(LayoutItem.init)
        if self.layouts != layouts { self.layouts = layouts }
        var keys: [UUID: ShortcutKeys] = [:]
        for layout in shortcuts.all {
            keys[layout.id] = shortcuts.keys(of: layout.id).map(ShortcutKeys.init)
        }
        if keysByLayout != keys { keysByLayout = keys }
        let panelKeys = shortcuts.panelKeys.map(ShortcutKeys.init)
        if self.panelKeys != panelKeys { self.panelKeys = panelKeys }
        let recordedKeys = shortcuts.recordedKeys.map(ShortcutKeys.init)
        if self.recordedKeys != recordedKeys { self.recordedKeys = recordedKeys }
    }
}
