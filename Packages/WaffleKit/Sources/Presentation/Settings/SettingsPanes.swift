//
//  SettingsPanes.swift
//  WaffleKit — Presentation / Settings
//
//  Which pane Settings opens on. The pane left open is the screen's to keep; what to show when
//  it is gone — a removed pane, or one this build doesn't have — is decided here.
//

public enum SettingsPanes {
    /// The pane to show: `kept`, while it is one of `panes` — the first of them otherwise.
    public static func shown(kept: String?, among panes: [String]) -> String? {
        if let kept, panes.contains(kept) {
            return kept
        }
        return panes.first
    }
}
