//
//  GlobalHotkeys.swift
//  WaffleKit — Domain / UseCases
//
//  The hotkeys that work in any app: the grid panel's, and one per enabled GLOBAL layout — a
//  panel-only layout is the open panel's to read. Kept in line with the layouts as they change. A
//  combination runs one thing: the panel's first, then the first such layout in the list that has it.
//

import Foundation

@MainActor
public final class GlobalHotkeys {
    private let hotkeys: HotkeyGateway
    private let layouts: LayoutShortcuts
    /// Runs a layout whose hotkey went down.
    private var runLayout: (@MainActor (LayoutShortcut) -> Void)?
    /// Layouts whose hotkey is registered right now.
    private var registered: Set<UUID> = []

    public init(hotkeys: HotkeyGateway, layouts: LayoutShortcuts) {
        self.hotkeys = hotkeys
        self.layouts = layouts
    }

    /// Registers the panel's hotkey and the layouts', and follows the layouts from now on.
    public func install(gridPanel: @escaping @MainActor () -> Void,
                        layout runLayout: @escaping @MainActor (LayoutShortcut) -> Void) {
        hotkeys.watch(.gridPanel) { gridPanel() }
        self.runLayout = runLayout
        layouts.onChange = { [weak self] in self?.syncLayouts() }
        syncLayouts()
    }

    /// Brings the registered hotkeys in line with the saved layouts. A hotkey finds its layout by id
    /// when it goes DOWN, so only switching one on or off and global ↔ panel-only change what has to
    /// be registered.
    func syncLayouts() {
        let wanted = Set(layouts.all.filter { $0.isEnabled && $0.isGlobal }.map(\.id))
        for id in registered.subtracting(wanted) {
            hotkeys.stopWatching(.layout(id))
        }
        for id in wanted.subtracting(registered) {
            hotkeys.watch(.layout(id)) { [weak self] in
                guard let self, let layout = self.layouts.layout(id: id), layout.isEnabled, self.runs(layout) else { return }
                self.runLayout?(layout)
            }
        }
        registered = wanted
    }

    /// Whether `layout`'s keys run it: not when the panel has the same, nor when an enabled global
    /// layout above it in the list does. The recorders refuse a combination someone has, so two hold
    /// one only from before they did, or from a settings file changed by hand.
    private func runs(_ layout: LayoutShortcut) -> Bool {
        guard let keys = layouts.keys(of: layout.id) else { return true }
        guard layouts.panelKeys != keys else { return false }
        return layouts.all.first { $0.isEnabled && $0.isGlobal && layouts.keys(of: $0.id) == keys }?.id == layout.id
    }
}
