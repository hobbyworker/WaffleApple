//
//  LayoutShortcuts.swift
//  WaffleKit — Domain / UseCases
//
//  The saved layouts: their order, saving one, switching one off, deleting one — its keys go with
//  it — recording a layout's keys so that Cancel cancels, and who has a combination already. A layout's keys are kept apart from
//  it, in the slot of its id (`ShortcutSlot.layout`). A kept list with something in it that can't
//  be read shows what can be, and is kept aside before it is first written again.
//

import Foundation

@MainActor
public final class LayoutShortcuts {
    /// The layouts, in the order the list shows them.
    public private(set) var all: [LayoutShortcut]

    private let repository: LayoutShortcutRepository
    private let hotkeys: HotkeyGateway
    private let settings: GridSettings
    private let newID: () -> UUID
    /// The kept list holds something that couldn't be read — it goes aside before the first save.
    private var keepsAsideBeforeSaving: Bool
    /// Called after every change — the global hotkeys follow it (`GlobalHotkeys`).
    var onChange: (@MainActor () -> Void)?
    /// Called when the kept list, holding something that couldn't be read, went aside before a save — the developer
    /// log tells of it.
    public var onKeptAside: (@MainActor () -> Void)?
    /// Called when the list was read again from where it is kept (`reload`) — whoever shows it reads it again.
    public var onReload: (@MainActor () -> Void)?

    /// `newID` gives a new layout its id.
    public init(repository: LayoutShortcutRepository, hotkeys: HotkeyGateway, settings: GridSettings,
                newID: @escaping () -> UUID) {
        self.repository = repository
        self.hotkeys = hotkeys
        self.settings = settings
        self.newID = newID
        let kept = repository.load()
        self.all = kept.elements
        self.keepsAsideBeforeSaving = kept.hasUnreadable
    }

    /// The list as it is kept now — after something else replaced it (an import, a reset), so the
    /// list held here is never written over it. The global hotkeys follow.
    public func reload() {
        let kept = repository.load()
        all = kept.elements
        keepsAsideBeforeSaving = kept.hasUnreadable
        onChange?()
        onReload?()
    }

    public func layout(id: UUID) -> LayoutShortcut? {
        all.first { $0.id == id }
    }

    /// A layout not saved yet: on the grid the last one was saved on, covering all of it, switched
    /// on and global, with no name.
    public func newLayout() -> LayoutShortcut {
        let grid = settings.lastLayoutGrid
        return LayoutShortcut(id: newID(), name: "", grid: grid, area: grid.everything, isEnabled: true, isGlobal: true)
    }

    /// The name a layout is saved under, from what was typed: without the space around it. nil
    /// when nothing is left — a layout has a name.
    public nonisolated static func name(from typed: String) -> String? {
        let name = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    /// Adds `layout`, or replaces the one with its id. A new layout starts on its grid from now on.
    public func save(_ layout: LayoutShortcut) {
        if let index = all.firstIndex(where: { $0.id == layout.id }) {
            all[index] = layout
        } else {
            all.append(layout)
        }
        persist()
        settings.lastLayoutGrid = layout.grid
    }

    /// The layout and its keys.
    public func delete(id: UUID) {
        all.removeAll { $0.id == id }
        hotkeys.clearKeys(in: .layout(id))
        persist()
    }

    /// The list's switch — the same flag the editor sets, without opening it.
    public func setEnabled(_ isEnabled: Bool, id: UUID) {
        guard let index = all.firstIndex(where: { $0.id == id }), all[index].isEnabled != isEnabled else { return }
        all[index].isEnabled = isEnabled
        persist()
    }

    /// The order is only what the list shows — a shortcut fires the same wherever its row is. It is
    /// saved with the layouts, so it survives a restart and an export. `destination` is an offset
    /// in the list BEFORE the move, as a list's drag reports it.
    public func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        let moving = source.map { all[$0] }
        var rest = all
        for index in source.sorted(by: >) { rest.remove(at: index) }
        rest.insert(contentsOf: moving, at: destination - source.filter { $0 < destination }.count)
        all = rest
        persist()
    }

    /// The enabled, panel-only layout `press` belongs to — what a key pressed in the open panel runs.
    public func panelLayout(matching press: KeyPress) -> LayoutShortcut? {
        all.first { $0.isEnabled && !$0.isGlobal && hotkeys.keys(in: .layout($0.id), match: press) }
    }

    // MARK: - Keys

    /// A layout's keys; nil when it has none.
    public func keys(of id: UUID) -> Hotkey? {
        hotkeys.keys(in: .layout(id))
    }

    /// The grid panel's own keys — they work from anywhere; none: the panel opens from the menu bar
    /// only.
    public var panelKeys: Hotkey? {
        get { hotkeys.keys(in: .gridPanel) }
        set { hotkeys.setKeys(newValue, in: .gridPanel) }
    }

    /// The editor opens: its recording starts from the layout's keys.
    public func beginRecordingKeys(for id: UUID) {
        hotkeys.copyKeys(from: .layout(id), to: .layoutDraft)
    }

    /// What the editor has recorded so far.
    public var recordedKeys: Hotkey? {
        hotkeys.keys(in: .layoutDraft)
    }

    /// The editor recorded `keys` — or none.
    public func record(_ keys: Hotkey?) {
        hotkeys.setKeys(keys, in: .layoutDraft)
    }

    /// Cancel: the recording goes, the layout's keys stay as they were.
    public func discardRecordedKeys() {
        hotkeys.clearKeys(in: .layoutDraft)
    }

    /// Save: the recording becomes the layout's keys.
    public func keepRecordedKeys(for id: UUID) {
        hotkeys.copyKeys(from: .layoutDraft, to: .layout(id))
        hotkeys.clearKeys(in: .layoutDraft)
    }

    /// Who has `keys` already, other than `owner`: the panel's shortcut, another layout — on or off,
    /// global or the panel's — or macOS or another app. nil when they are free for it: a combination
    /// does one thing.
    public func conflict(for keys: Hotkey, owner: ShortcutSlot) -> ShortcutConflict? {
        if owner != .gridPanel, panelKeys == keys { return .gridPanel }
        let ownerID: UUID? = if case .layout(let id) = owner { id } else { nil }
        if let other = all.first(where: { $0.id != ownerID && self.keys(of: $0.id) == keys }) {
            return .layout(name: other.name)
        }
        return hotkeys.isAvailable(keys) ? nil : .otherApp
    }

    private func persist() {
        if keepsAsideBeforeSaving {
            repository.keepAside()
            keepsAsideBeforeSaving = false
            onKeptAside?()
        }
        repository.save(all)
        onChange?()
    }
}
