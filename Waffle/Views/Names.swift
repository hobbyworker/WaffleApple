//
//  Names.swift
//  Waffle — Views
//
//  The words the screens put to what Presentation hands them. Every `switch` here is
//  exhaustive, so a new case doesn't compile until it has its words.
//

import Presentation
import SwiftUI

/// What macOS calls this permission, in the words of the Mac it is running on.
enum AccessibilityPermission {
    /// macOS 27 renamed the permission in the interface, and macOS 27.3 renamed it again:
    /// "Accessibility" until 26, "Device Control and Data Access" from 27.0 to 27.2,
    /// "System & App Protection Override" from 27.3. Nothing under the surface moved —
    /// `AXIsProcessTrusted()` and the TCC service are unchanged — so this is only about
    /// showing people the words their own Mac shows them. When the deployment floor passes
    /// one of these, delete its check and the name before it.
    static var name: String {
        if #available(macOS 27.3, *) {
            String(localized: "System & App Protection Override")
        } else if #available(macOS 27, *) {
            String(localized: "Device Control and Data Access")
        } else {
            String(localized: "Accessibility")
        }
    }

    /// How to allow it in the list the button opens. Until macOS 27.2 the app is already in the
    /// list with a switch to turn on; from 27.3 there is no switch, and the app is added with +.
    static func howToAllow(appName: String) -> String {
        if #available(macOS 27.3, *) {
            String(localized: "Click Open Privacy Settings, add \(appName) with the + button below the list that opens, and allow it. You can use it the moment you do — no need to relaunch.")
        } else {
            String(localized: "Click Open Privacy Settings and turn on \(appName) in the list that opens. You can use it the moment you do — no need to relaunch.")
        }
    }
}

extension PaletteSpot {
    /// What VoiceOver says for the spot's button. The sides are the margin labels' words.
    var title: LocalizedStringKey {
        switch self {
        case .topLeft:     "Top Left"
        case .top:         "Top"
        case .topRight:    "Top Right"
        case .left:        "Left"
        case .right:       "Right"
        case .bottomLeft:  "Bottom Left"
        case .bottomRight: "Bottom Right"
        }
    }
}

extension UILanguage {
    /// A language's name in its own script — someone looking for their language recognises it
    /// there, not in English. The same in every language of the app, so not translated.
    static func name(of code: String) -> String {
        names[code] ?? code
    }

    private static let names: [String: String] = [
        "en": "English",
        "ko": "한국어",
        "ja": "日本語",
        "zh-Hans": "简体中文",
        "zh-Hant": "繁體中文",
        "es": "Español",
        "es-419": "Español (Latinoamérica)",
        "pt-PT": "Português (Portugal)",
        "pt-BR": "Português (Brasil)",
        "fr": "Français",
        "de": "Deutsch",
        "it": "Italiano",
        "nl": "Nederlands",
        "pl": "Polski",
        "ru": "Русский",
        "sv": "Svenska",
        "tr": "Türkçe",
        "id": "Bahasa Indonesia",
        "vi": "Tiếng Việt",
        "th": "ไทย",
        "hi": "हिन्दी",
        "ar": "العربية",
    ]
}

extension PaletteSpot {
    /// The spot's name inside a sentence — the developer log's.
    var name: String {
        switch self {
        case .topLeft:     String(localized: "Top Left")
        case .top:         String(localized: "Top")
        case .topRight:    String(localized: "Top Right")
        case .left:        String(localized: "Left")
        case .right:       String(localized: "Right")
        case .bottomLeft:  String(localized: "Bottom Left")
        case .bottomRight: String(localized: "Bottom Right")
        }
    }
}

extension DeveloperLogLine {
    /// The line as the developer log keeps it. `appName` names the app in a settings file's reasons.
    func text(appName: String) -> String {
        switch self {
        case .started(.normal, let version): String(localized: "Started: \(version)")
        case .started(.atLogin, let version): String(localized: "Started at login: \(version)")
        case .started(.relaunched, let version): String(localized: "Started again after a relaunch: \(version)")
        case .placed(.gridPanel, let facts): String(localized: "Placed by the grid panel: \(facts.placed)")
        case .noWindow(.gridPanel): String(localized: "Grid panel found no window to place")
        case .notPlaced(.gridPanel, let facts): String(localized: "Couldn't place with the grid panel: \(facts.notPlaced)")
        case .placed(.layoutShortcut, let facts): String(localized: "Placed by a layout shortcut: \(facts.placed)")
        case .noWindow(.layoutShortcut): String(localized: "Layout shortcut found no window to place")
        case .notPlaced(.layoutShortcut, let facts):
            String(localized: "Couldn't place with a layout shortcut: \(facts.notPlaced)")
        case .placed(.corner, let facts): String(localized: "Placed by Corner: \(facts.placed)")
        case .noWindow(.corner): String(localized: "Corner found no window to place")
        case .notPlaced(.corner, let facts): String(localized: "Couldn't place with Corner: \(facts.notPlaced)")
        case .permissionWindowShown:
            String(localized: "Showed the permission window: \(AccessibilityPermission.name) isn't allowed")
        case .permissionChanged(granted: true): String(localized: "\(AccessibilityPermission.name) allowed")
        case .permissionChanged(granted: false): String(localized: "\(AccessibilityPermission.name) no longer allowed")
        case .cornerOpened(let spot): String(localized: "Corner opened: \(spot.name)")
        case .cornerClosed(let spot): String(localized: "Corner closed without a choice: \(spot.name)")
        case .keptAside(.layouts): String(localized: "Kept aside the layouts that couldn't be read")
        case .keptAside(.cornerPlaces(let spot)):
            String(localized: "Kept aside the places that couldn't be read: \(spot.name)")
        case .settingsExported(.done): String(localized: "Settings exported")
        case .settingsExported(let outcome): String(localized: "Settings not exported: \(outcome.reason(appName: appName))")
        case .settingsImported(.done): String(localized: "Settings imported")
        case .settingsImported(let outcome): String(localized: "Settings not imported: \(outcome.reason(appName: appName))")
        case .settingsReset: String(localized: "All settings reset")
        case .relaunching(.language): String(localized: "Relaunching to apply the language")
        case .relaunching(.importedSettings): String(localized: "Relaunching to apply the imported settings")
        case .relaunchFailed(let domain, let code):
            // The error as the system names it — its domain and code — for the developer to look up.
            String(localized: "Couldn't start a new copy of the app: \("\(domain) \(code)")")
        }
    }
}

extension PlacementFacts {
    /// What a part with nothing to tell reads as.
    private static let none = "—"

    /// The app, the grid and its area, the screen, and the window: where it was → where it was sent, and where it went.
    var placed: String {
        String(localized: "\(app ?? Self.none) · grid \(grid) · area \(area) · screen \(screen ?? Self.none) · window \(from ?? Self.none) → \(to ?? Self.none), took \(took ?? Self.none)")
    }

    /// The same, for a window that didn't move.
    var notPlaced: String {
        String(localized: "\(app ?? Self.none) · grid \(grid) · area \(area) · screen \(screen ?? Self.none) · window \(from ?? Self.none) → \(to ?? Self.none)")
    }
}

extension AppSettingsViewModel.SettingsFileOutcome {
    /// Why an export or an import didn't go through — the sentences the alert says.
    func reason(appName: String) -> String {
        switch self {
        case .done: ""
        case .notASettingsFile: String(localized: "This isn't a \(appName) settings file.")
        case .couldNotRead: String(localized: "The file couldn't be read.")
        case .newerFormat: String(localized: "This file is from a newer version of \(appName).")
        case .couldNotSave(.noPermission):
            String(localized: "You can't save to this location. You may not have permission, or it may be read-only. Choose another location.")
        case .couldNotSave(.outOfSpace):
            String(localized: "There isn't enough space on the disk. Free up some space or choose another location.")
        case .couldNotSave(.other): String(localized: "The file couldn't be written. Try saving it to another location.")
        case .notRelaunched: String(localized: "Couldn't restart \(appName).")
        }
    }
}
