//
//  ExtraFeature.swift
//  Waffle — Views
//
//  A feature that is not part of this repository: entries for the app's menus, rows for
//  Settings ▸ General, buttons for Settings ▸ About, a mark on the app's icons, a button beside the
//  grid panel's gear and a notice at its foot — and it hears of each window placed, and of each
//  value a pane from outside the repository writes. Which one a build has is decided when it
//  is compiled — `BrandComposition` — and the composition root makes it and hands it to the screens;
//  a checkout without one shows none of these. Its words arrive already localized — the feature owns
//  its own string table.
//

import Presentation
import SwiftUI

/// One entry of the app's menus, as the feature words it.
struct ExtraMenuItem {
    let title: String
    let isEnabled: Bool
    let action: @MainActor () -> Void
}

/// What a feature from outside the repository is told about the app it is in, when it is made.
struct ExtraFeatureContext {
    /// The app's name in the language it runs in.
    let appName: String
    /// The app's version, as Settings ▸ About shows it.
    let version: String
    /// Where the feature keeps what it remembers — under the keys it lists (`keptKeys`), no other.
    let settings: any ExtraPaneSettings
}

protocol ExtraFeature: AnyObject {
    /// Made once, last when the app is put together — a feature may start work of its own then.
    static func make(in context: ExtraFeatureContext) -> Self
    /// Every key the feature keeps a value under in the app's settings — its settings contract opens
    /// these and no other.
    nonisolated static var keptKeys: [String] { get }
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

    /// A window went where the user asked — the grid panel, a layout shortcut, Corner. True when that
    /// brings a notice for the grid panel: it waits for the panel's next opening (`panelNotice`).
    func placed() -> Bool
    /// The panel opens with the notice `placed()` brought waiting: false when it is no longer wanted.
    func panelNoticeStillWanted() -> Bool
    /// A button beside the grid panel's gear, among its folded controls; pressed, it opens its pane
    /// of Settings as the gear opens Settings — the panel closes unless it is kept open. Nil for
    /// none. The panel asks as it draws, and draws again when an observable value it was read from
    /// changes.
    func panelButton() -> ExtraPanelButton?
    /// A pane from outside the repository wrote a value under one of its keys — the feature may
    /// show something that reads it (its button beside the gear).
    func paneValueChanged(forKey key: String)
    /// The notice at the grid panel's foot, made as the panel shows the one `placed()` brought.
    /// - Parameters:
    ///   - openPane: brings Settings up on the pane with this id.
    ///   - close: takes the notice down; the panel stays.
    func panelNotice(openPane: @escaping @MainActor (String) -> Void, close: @escaping @MainActor () -> Void) -> AnyView
}

/// A button of the feature's beside the grid panel's gear: its SF Symbol, its name — already in the
/// interface's language, read aloud and shown as the gear's is — and the pane of Settings it opens.
struct ExtraPanelButton {
    let symbol: String
    let name: String
    let pane: String
}

/// The feature from outside the repository hears of each window placed, and answers whether that
/// brings the grid panel a notice — the calls passed on. A build without one has nobody to hear, and
/// no notice comes.
final class ExtraFeaturePlacements: PanelNoticeSource {
    /// The feature — set once it is made, last when the app is put together.
    var feature: (any ExtraFeature)?

    func placed() -> Bool {
        feature?.placed() ?? false
    }

    func stillWanted() -> Bool {
        feature?.panelNoticeStillWanted() ?? false
    }
}
