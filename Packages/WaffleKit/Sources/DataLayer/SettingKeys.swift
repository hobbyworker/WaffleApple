//
//  SettingKeys.swift
//  WaffleKit — DataLayer
//
//  Every name the app's settings are kept under in UserDefaults — one list, for the repositories
//  that read and write them and for the settings file that carries them. The names are what
//  earlier versions wrote: renaming one would drop the value a user has set.
//

import Domain

enum SettingKeys {
    static func key(_ setting: Setting) -> String {
        switch setting {
        case .columns: "grid.columns"
        case .rows: "grid.rows"
        case .startsWithDefaultGrid: "grid.startsWithDefault"
        case .lastColumns: "grid.lastColumns"
        case .lastRows: "grid.lastRows"
        case .edgeMarginsEnabled: "margins.edgesEnabled"
        case .marginTop: "margins.top"
        case .marginLeft: "margins.left"
        case .marginBottom: "margins.bottom"
        case .marginRight: "margins.right"
        case .gapsEnabled: "margins.gapsEnabled"
        case .gapHorizontal: "margins.gapHorizontal"
        case .gapVertical: "margins.gapVertical"
        case .keepsPanelOpen: "panel.keepsOpen"
        case .showsResizePreview: "panel.showsPreview"
        // It once covered the grid too; renaming it would drop values already set.
        case .backgroundOpacity: "panel.opacity"
        case .gridOpacity: "panel.gridOpacity"
        case .showsGridControls: "panel.showsGridControls"
        case .cyclesScreens: "shortcuts.cyclesScreens"
        case .lastLayoutColumns: "shortcuts.lastColumns"
        case .lastLayoutRows: "shortcuts.lastRows"
        case .cornerPaletteEnabled: "cornerPalette.enabled"
        case .showsDockIcon: "showsDockIcon"
        case .developerMode: "developerModeEnabled"
        }
    }

    static let appearance = "appearanceMode"
    /// The language chosen in Settings ▸ UI — kept apart from `appleLanguages`, which macOS reads.
    static let language = "uiLanguageOverride"
    static let layouts = "layoutShortcuts"

    static func cornerPlaces(_ spot: ScreenSpot) -> String {
        switch spot {
        case .topLeft: "cornerPalette.topLeft"
        case .top: "cornerPalette.top"
        case .topRight: "cornerPalette.topRight"
        case .left: "cornerPalette.left"
        case .right: "cornerPalette.right"
        case .bottomLeft: "cornerPalette.bottomLeft"
        case .bottomRight: "cornerPalette.bottomRight"
        }
    }

    /// The languages the app runs in, as macOS reads them at launch.
    static let appleLanguages = "AppleLanguages"
    /// Right-to-left layout, as AppKit reads it at launch.
    static let textDirection = "AppleTextDirection"
    /// The frame AppKit keeps for SwiftUI's Settings window, under the window's autosave name — AppKit's own, written to
    /// the app's defaults whatever the app keeps its settings in.
    static let settingsWindowFrame = "NSWindow Frame com_apple_SwiftUI_Settings_window"

    /// Where a list that couldn't be read is kept aside before it is written again: `<key>.unreadable`,
    /// then `<key>.unreadable-2` and on. On this Mac only — the settings file doesn't carry it.
    static func aside(of key: String, _ number: Int) -> String {
        number == 1 ? key + asideMark : "\(key)\(asideMark)-\(number)"
    }

    /// Whether the app keeps something under `key` itself — its settings, the corner places, the
    /// layouts and their keys, a list kept aside, what macOS reads for it. A pane from outside the
    /// repository neither reads nor writes these.
    static func isAppsOwn(_ key: String) -> Bool {
        appsOwn.contains(key) || key.hasPrefix(KeyboardShortcutsHotkeys.storagePrefix)
            || wholeLists.contains { key.hasPrefix($0 + asideMark) }
    }

    private static let asideMark = ".unreadable"

    /// The lists written whole — the ones kept aside when they can't be read.
    private static let wholeLists = [layouts] + ScreenSpot.allCases.map(cornerPlaces)

    private static let appsOwn: Set<String> = Set(Setting.allCases.map(key))
        .union(ScreenSpot.allCases.map(cornerPlaces))
        .union([appearance, language, layouts, appleLanguages, textDirection])
}
