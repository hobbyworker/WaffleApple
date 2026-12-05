//
//  KeptAsideLog.swift
//  WaffleKit — Presentation
//
//  A kept list that couldn't be read whole goes aside before it is written over — the developer log tells of it.
//

import Domain

@MainActor
public enum KeptAsideLog {
    /// Writes a line to `log` whenever the layouts or a spot's places went aside.
    public static func watch(layouts: LayoutShortcuts, places: CornerPaletteSettings, log: @escaping DeveloperLogWriter) {
        layouts.onKeptAside = { log { [.keptAside(.layouts)] } }
        places.onKeptAside = { spot in log { [.keptAside(.places(at: spot))] } }
    }
}
