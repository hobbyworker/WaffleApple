//
//  Settings.swift
//  WaffleKit — Domain / Repositories
//
//  The app's settings as the system keeps them, the corner palette's places, the settings file,
//  the files the user picks, and the app's place in macOS — opening at login, the Dock icon, the
//  language and layout direction of the next launch, relaunching. Where and under what names any
//  of it is kept is the data layer's.
//

import Foundation

/// Every setting the app keeps that is one value — what Settings and the panel read and write.
public enum Setting: CaseIterable, Sendable {
    // Settings ▸ Grid
    case columns, rows
    /// On: the panel opens with `columns` × `rows`; off: with the grid it had last.
    case startsWithDefaultGrid
    /// The panel's own grid — the one it had last.
    case lastColumns, lastRows

    // Settings ▸ Margins. Screen edges and the gaps between windows switch on and off apart.
    case edgeMarginsEnabled, marginTop, marginLeft, marginBottom, marginRight
    case gapsEnabled, gapHorizontal, gapVertical

    // The panel — Settings ▸ Grid, and the panel's own folded controls.
    case keepsPanelOpen, showsResizePreview
    /// Everything in the panel but the grid.
    case backgroundOpacity
    case gridOpacity
    /// Whether the panel's columns and rows controls are unfolded.
    case showsGridControls

    // Settings ▸ Shortcuts
    case cyclesScreens
    /// The grid of the layout saved last — a new one starts on it.
    case lastLayoutColumns, lastLayoutRows

    // Settings ▸ Corner
    case cornerPaletteEnabled

    // Settings ▸ UI
    case showsDockIcon

    // Settings ▸ Developer
    /// The developer log keeps lines only while it is on.
    case developerMode
}

/// The app's own settings — not the system-wide ones, nor another app's.
@MainActor
public protocol SettingsRepository: AnyObject {
    /// nil: not set, or not kept as that kind.
    func bool(_ setting: Setting) -> Bool?
    func int(_ setting: Setting) -> Int?
    func double(_ setting: Setting) -> Double?
    func set(_ value: Bool, for setting: Setting)
    func set(_ value: Int, for setting: Setting)
    func set(_ value: Double, for setting: Setting)

    /// nil: not set, or not one the app can read.
    func appearance() -> Appearance?
    func setAppearance(_ appearance: Appearance)
    /// nil: not set, or not one the app can read.
    func languageChoice() -> LanguageChoice?
    func setLanguageChoice(_ choice: LanguageChoice)

    /// Calls `changed` whenever a setting may have changed — written here or anywhere else in the
    /// app, at once, on the main actor. A setting that changed is read again from here; writing one
    /// from `changed` calls it again.
    func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch
}

/// What each spot of the corner palette offers, in order.
@MainActor
public protocol CornerPaletteRepository: AnyObject {
    /// nil: none kept. A place that can't be read is left out, and so is all of it when the list itself can't be —
    /// `hasUnreadable` says so.
    func items(at spot: ScreenSpot) -> KeptList<CornerPaletteItem>?
    func save(_ items: [CornerPaletteItem], at spot: ScreenSpot)
    /// The spot goes back to having nothing kept.
    func remove(at spot: ScreenSpot)
    /// Keeps what the spot keeps now, as it is, under a name of its own on this Mac — so that a change doesn't replace what
    /// couldn't be read. Once for the same value.
    func keepAside(at spot: ScreenSpot)
}

/// A part of what the user set, as a settings file carries it. Which parts go, and what an import
/// does with them, are `SettingsTransfer`'s; where each is kept, and under which names, the
/// archive's.
public enum SettingsPart: CaseIterable, Sendable {
    /// Every `Setting`.
    case settings
    /// What every spot of the corner palette offers.
    case cornerPlaces
    case layouts
    /// The key combinations — the panel's and the layouts'.
    case shortcutKeys
    case appearance
    /// The language chosen, and the one the next launch runs in.
    case language
    /// What the panes and the feature from outside this repository keep, under the keys they list.
    case outside
}

/// Every setting at once — the settings file, and a reset.
@MainActor
public protocol SettingsArchive: AnyObject {
    /// The settings file's extension, without the dot — what its form is called.
    var fileExtension: String { get }
    /// The kept values of `parts`, in a file of the app's own — nil when they can't be put in one.
    /// Written even when nothing has been changed, so the export never silently does nothing.
    func exportData(_ parts: [SettingsPart]) -> Data?
    /// The kept values of `clearing` go, then the file's values of `taking` come in — at once. A
    /// value of the wrong kind is skipped. Changes nothing, and says why, if the file isn't this
    /// app's. Which parts, and whether what the file leaves out goes back to its default, are the
    /// caller's.
    func importData(_ data: Data, taking: [SettingsPart], clearing: [SettingsPart]) throws(SettingsImportError)
    /// Every setting gone, whatever it is — what the app had when it first ran.
    func removeAll()
}

/// Files the user chose.
public protocol UserFiles: Sendable {
    /// Written whole or not at all; when it can't be, why.
    func write(_ data: Data, to url: URL) throws(FileWriteFailure)
    /// The file's bytes; nil when it can't be read.
    func read(from url: URL) -> Data?
}

/// The app's place in macOS.
@MainActor
public protocol AppSystem: AnyObject {
    /// Whether the app opens at login — the system's answer, not a stored setting.
    var launchesAtLogin: Bool { get }
    /// False when the system refuses.
    func setLaunchesAtLogin(_ on: Bool) -> Bool
    /// A Dock icon and an app menu, or a menu-bar app without either.
    func showDockIcon(_ shows: Bool)
    /// The languages the app runs in from its next launch on — nil: the system's own order.
    func setPreferredLanguages(_ codes: [String]?)
    /// Lays the app out right to left from now on, read once at launch — or leaves it to the system.
    func setRightToLeftLayout(_ on: Bool)
    /// How this launch started — the facts the system gives while the app finishes launching.
    var thisLaunch: LaunchFacts { get }
    /// A new copy of the app, and this one quits once it runs — what the language, an
    /// import and a reset are read again by. Why not, when the new copy couldn't be started:
    /// this one then keeps running.
    func relaunch() async -> RelaunchFailure?
}
