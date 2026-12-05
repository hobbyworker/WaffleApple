//
//  HotkeyCoordinator.swift
//  WaffleKit — Presentation
//
//  What the global hotkeys do here: the panel's opens and closes the grid panel, a layout's runs
//  it. Which hotkeys there are is the Domain's (`GlobalHotkeys`).
//

import Domain

@MainActor
public final class HotkeyCoordinator {
    private let panel: GridPanelController
    private let runner: LayoutRunner
    private let hotkeys: GlobalHotkeys

    public init(panel: GridPanelController, runner: LayoutRunner, hotkeys: GlobalHotkeys) {
        self.panel = panel
        self.runner = runner
        self.hotkeys = hotkeys
    }

    public func install() {
        hotkeys.install(gridPanel: { [weak self] in self?.panel.toggle() },
                        layout: { [weak self] in self?.runner.run($0) })
    }
}
