//
//  InterfaceSettingsViewModel.swift
//  WaffleKit — Presentation / Settings
//
//  Settings ▸ UI: light or dark, the language for the next launch, the Dock icon. Each as kept,
//  moved here the moment it changes. Which pane the Settings window shows is the screen's own.
//

import Domain
import Observation

@MainActor
@Observable
public final class InterfaceSettingsViewModel {
    /// Switching is live: every window of the app follows at once.
    public var appearance = AppearanceMode.system {
        didSet { if !isReading { settings.appearance = appearance.appearance } }
    }

    /// The language picker's choice — `UILanguage.system` or a language code. It changes through
    /// `chooseLanguage(_:)`, which also sets it up for the next launch.
    public private(set) var languageChoice = UILanguage.system {
        didSet { if !isReading { settings.languageChoice = Self.choice(languageChoice) } }
    }

    /// The Dock choice: kept, and the Dock icon and app menu follow at once.
    public var showsDockIcon = InterfaceSettings.Default.showsDockIcon {
        didSet {
            guard !isReading else { return }
            settings.showsDockIcon = showsDockIcon
            settings.showDockIcon(showsDockIcon)
        }
    }

    @ObservationIgnored private let settings: InterfaceSettings
    @ObservationIgnored private var watch: SettingsWatch?
    @ObservationIgnored private var isReading = false
    /// Where a relaunch is written. Set by the composition root.
    @ObservationIgnored public var developerLog: DeveloperLogWriter?

    public init(settings: InterfaceSettings) {
        self.settings = settings
        read()
        watch = settings.watchChanges { [weak self] in self?.read() }
    }

    /// Picks `choice` — `UILanguage.system` or a language code: kept now, and the languages of the
    /// next launch set to it. True when it changed — the app runs in it only after a relaunch, so
    /// that is the time to offer one.
    public func chooseLanguage(_ choice: String) -> Bool {
        guard choice != languageChoice else { return false }
        languageChoice = choice
        settings.applyLanguageForNextLaunch(Self.choice(choice))
        return true
    }

    /// The kept Dock choice, applied at launch.
    public func applyStoredDockIcon() {
        settings.applyStoredDockIcon()
    }

    /// Lays this launch out in `language`'s direction — before anything is laid out: AppKit settles
    /// the direction the first time it is asked.
    public func matchLayoutDirection(toLanguage language: String?) {
        settings.matchLayoutDirection(toLanguage: language)
    }

    /// A new copy in the chosen language. False when it couldn't be started: the screen tells the
    /// user to quit and open the app.
    public func relaunch() async -> Bool {
        developerLog? { [.relaunching(.language)] }
        guard let failure = await settings.relaunch() else { return true }
        developerLog? { [.relaunchFailed(domain: failure.domain, code: failure.code)] }
        return false
    }

    private static func choice(_ tag: String) -> LanguageChoice {
        tag == UILanguage.system ? .followSystem : .language(tag)
    }

    private static func tag(_ choice: LanguageChoice) -> String {
        switch choice {
        case .followSystem: UILanguage.system
        case .language(let code): code
        }
    }

    private func read() {
        isReading = true
        defer { isReading = false }
        let appearance = AppearanceMode(settings.appearance)
        if self.appearance != appearance { self.appearance = appearance }
        let languageChoice = Self.tag(settings.languageChoice)
        if self.languageChoice != languageChoice { self.languageChoice = languageChoice }
        if showsDockIcon != settings.showsDockIcon { showsDockIcon = settings.showsDockIcon }
    }
}
