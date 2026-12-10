//
//  CompositionRoot.swift
//  Waffle — App
//
//  The single place where concrete adapters are wired into the abstractions they
//  satisfy — and the only file in the app that imports Domain and DataLayer. The
//  screens see Presentation alone (`make check`). It also hands the inner layers what
//  they must not read for themselves: the clock, waits, a timer, the time zone, the language.
//

import AppKit
import DataLayer
import Domain
import Foundation
import Presentation
import SwiftUI

/// What the app runs on, built once at launch and kept for its lifetime. Only holds — what happens
/// at launch and in which order is `AppLaunch`'s.
final class AppServices {
    let launch: AppLaunch
    let accessibility: AccessibilityMonitor
    let layouts: LayoutShortcutStore
    let panel: GridPanelController
    let menuBar: MenuBarModel
    /// The menu-bar item — in the menu bar once the app has finished launching (`install()`).
    let statusItem: StatusItemController
    let settings: AppSettingsViewModel
    let interface: InterfaceSettingsViewModel
    let grid: GridSettingsViewModel
    let corner: CornerPaletteSettingsViewModel
    let developerLog: DeveloperLog
    let logWindow: LogWindow
    /// A feature from outside this repository, as this build has it — nil without one.
    let extraFeature: (any ExtraFeature)?
    let appInfo: AppInfo
    let extraPanes: ExtraPanes
    let settingsWindow: SettingsWindowOpener
    /// Where the screens keep their own view state (`@AppStorage`) — the defaults the app keeps its settings in.
    let appStorage: UserDefaults
    /// The windows the controllers drive — held here, since a controller holds its own weakly.
    private let windows: [AnyObject]

    init(launch: AppLaunch, accessibility: AccessibilityMonitor, layouts: LayoutShortcutStore,
         panel: GridPanelController, menuBar: MenuBarModel, statusItem: StatusItemController,
         settings: AppSettingsViewModel,
         interface: InterfaceSettingsViewModel, grid: GridSettingsViewModel, corner: CornerPaletteSettingsViewModel,
         developerLog: DeveloperLog, logWindow: LogWindow,
         extraFeature: (any ExtraFeature)?, appInfo: AppInfo, extraPanes: ExtraPanes,
         settingsWindow: SettingsWindowOpener, appStorage: UserDefaults, windows: [AnyObject]) {
        self.launch = launch
        self.accessibility = accessibility
        self.layouts = layouts
        self.panel = panel
        self.menuBar = menuBar
        self.statusItem = statusItem
        self.settings = settings
        self.interface = interface
        self.grid = grid
        self.corner = corner
        self.developerLog = developerLog
        self.logWindow = logWindow
        self.extraFeature = extraFeature
        self.appInfo = appInfo
        self.extraPanes = extraPanes
        self.settingsWindow = settingsWindow
        self.appStorage = appStorage
        self.windows = windows
    }
}

enum CompositionRoot {
    static func makeServices() -> AppServices {
        // A launch a test started keeps nothing in the app's own defaults and folder — see `testRunName`.
        let bundleIdentifier = Bundle.main.bundleIdentifier ?? ""
        let testRun = Self.testRunName(environment: ProcessInfo.processInfo.environment, appIdentifier: bundleIdentifier)
        let defaults = testRun.map { TestRunStorage.emptiedDefaults($0) } ?? .standard
        let store: SettingsRepository = UserDefaultsSettingsRepository(defaults: defaults)
        // The app's place in macOS — a test's launch lays the app out in its own arguments, keeps the login item in
        // memory and never relaunches (`TestRunAppSystem`).
        let system: AppSystem = testRun == nil ? MacAppSystem(defaults: defaults) : TestRunAppSystem(defaults: defaults)
        let launchAtLogin = LaunchAtLogin(system: system)
        let interfaceSettings = InterfaceSettings(store: store, system: system)

        let appInfo = Self.appInfo
        // Other apps' windows are reachable only through the Accessibility API,
        // which is why the app ships unsandboxed (`Waffle.entitlements`).
        let windows: WindowGateway = AXWindowRepository()
        let screens: ScreenGateway = NSScreenRepository()
        // The hotkey package keeps its keys in the app's own defaults whatever the settings use — a test's launch keeps
        // them in memory instead, and registers none.
        let hotkeyKeys: HotkeyGateway = testRun == nil ? KeyboardShortcutsHotkeys() : HotkeysInMemory()
        let feedback = SystemBeep()
        let settingsWindow = SettingsWindowOpener()
        let extraPaneProvider = BrandComposition.extraPaneProvider
        let paneValues = PaneValues(UserDefaultsPaneValues(keys: extraPaneProvider?.keptKeys ?? [], defaults: defaults))
        let extraPanes = ExtraPanes(provider: extraPaneProvider, settings: paneValues,
                                    baseName: Bundle.main.infoDictionary?["CFBundleName"] as? String)
        let extraFeatureType = BrandComposition.extraFeature

        let gridSettings = GridSettings(store: store)
        let cornerSettings = CornerPaletteSettings(store: store, places: UserDefaultsCornerPaletteRepository(defaults: defaults),
                                                   newID: UUID.init)
        let interface = InterfaceSettingsViewModel(settings: interfaceSettings)

        let accessibility = AccessibilityMonitor(access: AccessibilityAccess(permission: AccessibilityPermissionRepository()),
                                                 ticks: Self.ticks)
        let permissionWindow = PermissionWindow(monitor: accessibility, interface: interface, appName: appInfo.name)
        accessibility.window = permissionWindow

        let shortcuts = LayoutShortcuts(repository: UserDefaultsLayoutShortcutRepository(defaults: defaults), hotkeys: hotkeyKeys,
                                        settings: gridSettings, newID: UUID.init)
        let layouts = LayoutShortcutStore(shortcuts: shortcuts)
        // Each window placed is told to the feature from outside the repository, once it is made (below).
        let featurePlacements = ExtraFeaturePlacements()
        let panelNotice = PanelNotice(source: featurePlacements)
        let runner = LayoutRunner(applyLayout: ApplyLayoutShortcutUseCase(windows: windows, screens: screens,
                                                                          settings: gridSettings),
                                  accessibility: accessibility, feedback: feedback, placements: panelNotice)
        let panel = GridPanelController(placeWindow: PlaceWindowUseCase(windows: windows, screens: screens,
                                                                        settings: gridSettings),
                                        settings: gridSettings, layouts: shortcuts, runner: runner,
                                        accessibility: accessibility, feedback: feedback, notice: panelNotice,
                                        iconSide: GridPanelView.iconSide, now: Date.init)

        let hotkeys = HotkeyCoordinator(panel: panel, runner: runner,
                                        hotkeys: GlobalHotkeys(hotkeys: hotkeyKeys, layouts: shortcuts))

        let cornerPalette = CornerPaletteController(
            palette: CornerPaletteUseCase(windows: windows, screens: screens, tiling: WindowManagerTilingRepository(),
                                          mouse: GlobalMouseWatcher(), settings: cornerSettings, grid: gridSettings),
            grid: gridSettings, feedback: feedback, placements: panelNotice, now: Self.elapsedTime(),
            sleep: { try await Task.sleep(for: $0) })
        let paletteWindows = CornerPaletteWindows(model: cornerPalette.model, interface: interface)
        cornerPalette.presenter = paletteWindows

        let archive = UserDefaultsSettingsArchive(defaults: defaults, domain: testRun ?? bundleIdentifier,
                                                  extraStringKeys: extraPanes.archivedStringKeys,
                                                  extraBoolKeys: extraFeatureType?.archivedBoolKeys ?? [])
        let settings = AppSettingsViewModel(
            launchAtLogin: launchAtLogin,
            transfer: SettingsTransfer(archive: archive, files: UserChosenFiles(), system: system, layouts: shortcuts),
            fileName: ProcessInfo.processInfo.processName, now: Date.init, timeZone: .autoupdatingCurrent,
            sleep: { try await Task.sleep(for: $0) })

        let launch = AppLaunch(
            interface: interface, hotkeys: hotkeys, cornerPalette: cornerPalette, accessibility: accessibility,
            language: Bundle.main.preferredLocalizations.first,
            isHostingTests: testRun != nil,
            version: "\(appInfo.version) (\(appInfo.build))",
            launchAtLogin: launchAtLogin)

        // The developer log: kept in the app's own folder, by its bundle identifier, while developer mode is on — a test's
        // launch in the tests' folder, emptied: the book deletes what it finds while developer mode is off, and the tests'
        // emptied settings have it off. A saved copy starts with the build and the system. The screens word the lines;
        // whoever has something to say writes.
        let heading = DeveloperLogCopyHeading(
            app: ProcessInfo.processInfo.processName,
            version: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
            build: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "",
            bundleIdentifier: bundleIdentifier, system: ProcessInfo.processInfo.operatingSystemVersion)
        let developerLog = DeveloperLog(
            book: DeveloperLogBook(store: DeveloperLogFile(folder: testRun.map(TestRunStorage.emptiedFolder) ?? bundleIdentifier,
                                                           timeZone: .autoupdatingCurrent, heading: heading),
                                   settings: store),
            now: Date.init, timeZone: .autoupdatingCurrent, newID: UUID.init, locale: .autoupdatingCurrent,
            words: { [appName = appInfo.name] line in line.text(appName: appName) })
        let writeLog: DeveloperLogWriter = { lines in developerLog.append(lines) }
        launch.developerLog = writeLog
        accessibility.developerLog = writeLog
        panel.developerLog = writeLog
        runner.developerLog = writeLog
        cornerPalette.developerLog = writeLog
        settings.developerLog = writeLog
        interface.developerLog = writeLog
        KeptAsideLog.watch(layouts: shortcuts, places: cornerSettings, log: writeLog)
        // The log window keeps its own view state (`@AppStorage`) where the app keeps its settings.
        let logWindow = LogWindow(log: developerLog, interface: interface, appName: appInfo.name,
                                  fileStem: ProcessInfo.processInfo.processName,
                                  host: { NSHostingController(rootView: $0.defaultAppStorage(defaults)) })
        developerLog.window = logWindow

        // Last: a feature from outside the repository may start work of its own when it is made. It keeps what it
        // remembers under the keys it lists, and hears of each window placed from now on.
        let extraFeature = extraFeatureType?.make(in: ExtraFeatureContext(
            appName: appInfo.name, version: appInfo.version,
            settings: PaneValues(UserDefaultsPaneValues(keys: extraFeatureType?.keptKeys ?? [], defaults: defaults))))
        featurePlacements.feature = extraFeature
        // What the panes write, the feature hears of — it may show something that reads it.
        paneValues.written = { [weak extraFeature] key in extraFeature?.paneValueChanged(forKey: key) }
        // The panel's windows show the feature's notice, so they come after it. Its view keeps its own state where the
        // app keeps its settings.
        let panelWindows = GridPanelWindows(controller: panel, interface: interface, settingsWindow: settingsWindow,
                                            extraFeature: extraFeature,
                                            host: { PanelHostingView(rootView: $0.defaultAppStorage(defaults)) })
        panel.presenter = panelWindows
        let menuBar = MenuBarModel(accessibility: accessibility)
        let statusItem = StatusItemController(panel: panel, menuBar: menuBar, extraFeature: extraFeature,
                                              accessibility: accessibility, interface: interface,
                                              settingsWindow: settingsWindow, appName: appInfo.name)

        return AppServices(
            launch: launch, accessibility: accessibility, layouts: layouts, panel: panel,
            menuBar: menuBar, statusItem: statusItem, settings: settings,
            interface: interface, grid: GridSettingsViewModel(settings: gridSettings),
            corner: CornerPaletteSettingsViewModel(settings: cornerSettings),
            developerLog: developerLog, logWindow: logWindow, extraFeature: extraFeature,
            appInfo: appInfo, extraPanes: extraPanes, settingsWindow: settingsWindow, appStorage: defaults,
            windows: [permissionWindow, panelWindows, paletteWindows])
    }

    /// What a launch keeps what it remembers under when a test started it — nil when none did, and it keeps them in the
    /// app's own. XCTest starts the app as the host of its tests with variables of its own in the environment:
    /// `XCTestBundlePath`, the tests it brings, and `XCTestConfigurationFilePath` — either is enough. A test's launch
    /// then writes nothing of the user's — defaults, folder, login item — and reads none of the app's settings
    /// (`TestRunStorage`); AppKit alone still runs it in the language chosen for the app, unless the tests ask for another.
    static func testRunName(environment: [String: String], appIdentifier: String) -> String? {
        environment["XCTestBundlePath"] != nil || environment["XCTestConfigurationFilePath"] != nil
            ? TestRunStorage.name(for: appIdentifier) : nil
    }

    /// What the app says about itself, from its bundle and the build's brand settings.
    private static var appInfo: AppInfo {
        let bundle = Bundle.main
        return AppInfo(names: [bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String,
                               bundle.object(forInfoDictionaryKey: "CFBundleName") as? String,
                               ProcessInfo.processInfo.processName],
                       version: bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
                       build: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String,
                       copyright: BrandInfo.copyright, site: BrandInfo.siteURL,
                       language: bundle.preferredLocalizations.first)
    }

    /// A clock that only goes forward — the time since launch, on the system's continuous clock.
    private static func elapsedTime() -> () -> Duration {
        let clock = ContinuousClock()
        let start = clock.now
        return { start.duration(to: clock.now) }
    }

    /// Ticks on the main run loop — AppKit's timer, stopped by what this returns.
    private static func ticks(every interval: Duration,
                              _ tick: @escaping @MainActor @Sendable () -> Void) -> @MainActor () -> Void {
        let seconds = Double(interval.components.seconds) + Double(interval.components.attoseconds) / 1e18
        let timer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: true) { _ in
            MainActor.assumeIsolated { tick() }
        }
        return { timer.invalidate() }
    }
}

/// What a settings pane or a feature from outside the repository remembers, as the screens' contract asks
/// for it, kept by the data layer — the screens don't know the data layer, nor it them, so the two meet only
/// here. It passes the calls on, and tells `written` of each key written.
private final class PaneValues: ExtraPaneSettings {
    private let values: UserDefaultsPaneValues
    /// Told the key after each write — set once there is someone to tell.
    var written: (String) -> Void = { _ in }

    init(_ values: UserDefaultsPaneValues) {
        self.values = values
    }

    func string(forKey key: String) -> String? { values.string(forKey: key) }
    func setString(_ value: String, forKey key: String) { values.setString(value, forKey: key); written(key) }
    func bool(forKey key: String) -> Bool? { values.bool(forKey: key) }
    func setBool(_ value: Bool, forKey key: String) { values.setBool(value, forKey: key); written(key) }
    func int(forKey key: String) -> Int? { values.int(forKey: key) }
    func setInt(_ value: Int, forKey key: String) { values.setInt(value, forKey: key); written(key) }
    func removeValue(forKey key: String) { values.removeValue(forKey: key); written(key) }
}
