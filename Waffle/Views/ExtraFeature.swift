//
//  ExtraFeature.swift
//  Waffle — Views
//
//  A feature that is not part of this repository: entries for the app's menus, rows for
//  Settings ▸ General, buttons for Settings ▸ About, and a mark on the app's icons. Which one a
//  build has is decided when it is compiled — `BrandComposition` — and the composition root makes it
//  and hands it to the screens; a checkout without one shows none of these. Its words arrive
//  already localized — the feature owns its own string table.
//

import SwiftUI

/// One entry of the app's menus, as the feature words it.
struct ExtraMenuItem {
    let title: String
    let isEnabled: Bool
    let action: @MainActor () -> Void
}

protocol ExtraFeature: AnyObject {
    /// Made once, last when the app is put together — a feature may start work of its own then.
    static func make() -> Self
    /// Switches the feature keeps that the settings export carries, under their keys.
    nonisolated static var archivedBoolKeys: [String] { get }

    /// Entries for the app's menus, just above Settings… in each. The menu-bar menu asks each time it
    /// opens; the app menu reads them as it draws, and draws again when an observable value they were
    /// read from changes.
    func menuItems() -> [ExtraMenuItem]
    /// Rows for the end of Settings ▸ General's App section.
    func generalRows() -> AnyView
    /// Buttons for the top of Settings ▸ About's stack.
    func aboutButtons() -> AnyView
    /// What the mark on the app's icons says — a dot on the menu-bar item, a badge on the Dock icon;
    /// VoiceOver reads it. Nil while the icons carry none.
    func mark(appName: String) -> String?
    /// Calls `changed` whenever the mark may have changed; one watcher. The menu-bar item is
    /// AppKit's and can't observe the way a SwiftUI view does.
    func watchMark(_ changed: @escaping @MainActor () -> Void)
}
