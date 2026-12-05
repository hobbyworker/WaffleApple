//
//  InterfaceSettings.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  The interface itself: light or dark, the language — chosen in the app, applied at the next
//  launch — and the layout direction that goes with it, and the Dock icon.
//

import Foundation

@MainActor
public final class InterfaceSettings {
    public enum Default {
        /// A menu-bar app by default; the Dock icon and app menu are the user's to turn on.
        public static let showsDockIcon = false
    }

    private let store: SettingsRepository
    private let system: AppSystem

    public init(store: SettingsRepository, system: AppSystem) {
        self.store = store
        self.system = system
    }

    // MARK: - Appearance

    /// Switching is live: every window of the app follows at once.
    public var appearance: Appearance {
        get { store.appearance() ?? .system }
        set { store.setAppearance(newValue) }
    }

    // MARK: - Language

    /// The choice in Settings ▸ UI. It is kept apart from the languages the next launch uses, so
    /// choosing doesn't take effect until the app runs again.
    public var languageChoice: LanguageChoice {
        get { store.languageChoice() ?? .followSystem }
        set { store.setLanguageChoice(newValue) }
    }

    /// The app runs in `choice` from its next launch on — the system's own order for
    /// `.followSystem`.
    public func applyLanguageForNextLaunch(_ choice: LanguageChoice) {
        switch choice {
        case .followSystem: system.setPreferredLanguages(nil)
        case .language(let code): system.setPreferredLanguages([code])
        }
    }

    /// The layout direction that goes with the language the app runs in. Left alone, macOS lays the
    /// app out by the system's language, not the app's: a right-to-left language chosen in the app
    /// would come out in an app still laid out left to right. So the app is laid out right to left
    /// for any right-to-left language — by its direction, not by its name — and otherwise left to
    /// the system. Read once at launch: call this before anything is laid out.
    public func matchLayoutDirection(toLanguage language: String?) {
        system.setRightToLeftLayout(Self.readsRightToLeft(language))
    }

    public nonisolated static func readsRightToLeft(_ language: String?) -> Bool {
        guard let language else { return false }
        return Locale.Language(identifier: language).characterDirection == .rightToLeft
    }

    // MARK: - Dock

    /// The kept choice. Changing it doesn't show or hide the icon — `showDockIcon(_:)` does.
    public var showsDockIcon: Bool {
        get { store.bool(.showsDockIcon) ?? Default.showsDockIcon }
        set { store.set(newValue, for: .showsDockIcon) }
    }

    /// The Dock icon and app menu, on or off right away.
    public func showDockIcon(_ shows: Bool) {
        system.showDockIcon(shows)
    }

    /// The kept choice, applied at launch.
    public func applyStoredDockIcon() {
        system.showDockIcon(showsDockIcon)
    }

    // MARK: -

    /// A new copy of the app, which reads the language again — why not, when it couldn't be started.
    public func relaunch() async -> RelaunchFailure? {
        await system.relaunch()
    }

    /// Calls `changed` whenever a setting may have changed, until the watch is cancelled.
    public func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        store.watchChanges(changed)
    }
}
