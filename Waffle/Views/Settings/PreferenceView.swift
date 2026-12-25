//
//  PreferenceView.swift
//  Waffle — Views / Settings
//
//  The Settings window: a sidebar with the everyday panes on top, a divider, then
//  the utility panes. Panes are sorted by what they affect.
//

import SwiftUI
import AppKit
import KeyboardShortcuts
import Presentation

struct PreferenceView: View {
    /// A feature from outside this repository, as this build has it — nil without one.
    let extraFeature: (any ExtraFeature)?
    let layouts: LayoutShortcutStore
    let accessibility: AccessibilityMonitor
    let settings: AppSettingsViewModel
    @Bindable var interface: InterfaceSettingsViewModel
    let grid: GridSettingsViewModel
    let corner: CornerPaletteSettingsViewModel
    let developerLog: DeveloperLog
    let logWindow: LogWindow
    let appInfo: AppInfo
    /// Panes from outside this repository, as this build has them.
    let extraPanes: ExtraPanes
    /// A pane asked for from outside Settings — shown at once, then kept as the pane shown.
    let paneRequest: SettingsPaneRequest

    /// The pane shown — the screen's own, kept so the window opens on it again and the app menu's
    /// About item can pick the About pane before calling `openSettings()`.
    @AppStorage(PreferenceTab.storageKey) private var settingsPane: String?

    /// The sheet shown over the window, asked for by a pane.
    @State private var sheet: SettingsSheet?

    /// Panes that live outside this repository, listed after the built-in ones.
    private var outsidePanes: [ExtraPane] {
        extraPanes.panes(appName: appInfo.name, sharedHomePage: appInfo.sharedHomePage)
    }

    /// The pane kept, while it is still there — what shows otherwise is `SettingsPanes`'.
    private var selection: Binding<String> {
        Binding(
            get: {
                let panes = (PreferenceTab.primary + PreferenceTab.secondary).map(\.rawValue) + outsidePanes.map(\.id)
                return SettingsPanes.shown(kept: paneRequest.pane ?? settingsPane, among: panes) ?? PreferenceTab.general.rawValue
            },
            set: { settingsPane = $0 }
        )
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            detail
        }
        .frame(width: 700, height: 520)
        .textContentType(.noAutoFill)
        .onChange(of: paneRequest.pane, initial: true) { _, pane in
            guard let pane else { return }
            settingsPane = pane
            paneRequest.pane = nil
        }
        .sheet(item: $sheet) { content(of: $0) }
    }

    @ViewBuilder
    private func content(of sheet: SettingsSheet) -> some View {
        switch sheet {
        case .resetConfirmation(let hold):
            ResetConfirmationSheet(appName: appInfo.name, hold: hold)
        case .layout(let editor, let onSave):
            LayoutShortcutEditor(editor: editor, onSave: onSave)
        case .place(let editor):
            CornerPaletteItemEditor(editor: editor)
        case .licenses:
            LicensesSheet(appName: appInfo.name)
        }
    }

    private var sidebar: some View {
        List(selection: selection) {
            ForEach(PreferenceTab.primary) { tab in
                PreferenceSidebarLabel(tab).tag(tab.rawValue)
            }
            // A `Divider()` row carries no tag, so it stays non-selectable.
            Divider()
            ForEach(PreferenceTab.secondary) { tab in
                PreferenceSidebarLabel(tab).tag(tab.rawValue)
            }
            ForEach(outsidePanes) { pane in
                PreferenceSidebarLabel(pane).tag(pane.id)
            }
        }
        .listStyle(.sidebar)
        .frame(width: 200)
    }

    @ViewBuilder
    private var detail: some View {
        if let tab = PreferenceTab(rawValue: selection.wrappedValue) {
            switch tab {
            case .general:
                general
            case .grid:
                GridPreferencePane(settings: grid)
            case .margins:
                MarginsPreferencePane(settings: grid)
            case .shortcuts:
                ShortcutsPreferencePane(store: layouts, settings: grid, sheet: $sheet)
            case .cornerPalette:
                CornerPalettePreferencePane(settings: corner, sheet: $sheet)
            case .permissions:
                PermissionsPreferencePane(accessibility: accessibility, appName: appInfo.name)
            case .ui:
                UIPreferencePane(interface: interface, appName: appInfo.name)
            case .developer:
                DeveloperPreferencePane(log: developerLog, logWindow: logWindow)
            case .about:
                AboutPreferencePane(extraFeature: extraFeature, appInfo: appInfo, sheet: $sheet)
            }
        } else if let pane = outsidePanes.first(where: { $0.id == selection.wrappedValue }) {
            pane.content()
        } else {
            general
        }
    }

    private var general: some View {
        GeneralPreferencePane(extraFeature: extraFeature, settings: settings, layouts: layouts, appName: appInfo.name,
                              sheet: $sheet)
    }
}

/// The sheets the Settings window shows. They hang on the window's root, never on a pane: on macOS 14 a sheet on a
/// pane that wasn't the first one drawn doesn't open.
enum SettingsSheet: Identifiable {
    /// The whole-settings reset, held to confirm. The hold is made when the sheet comes up.
    case resetConfirmation(hold: () -> ResetHold)
    /// A layout shortcut, new or changed — with what to do with the saved one's id.
    case layout(LayoutEditor, onSave: (UUID) -> Void)
    /// A place of the corner palette, new or changed.
    case place(PlaceEditor)
    case licenses

    enum ID: Hashable {
        case resetConfirmation, editor(ObjectIdentifier), licenses
    }

    var id: ID {
        switch self {
        case .resetConfirmation: .resetConfirmation
        case .layout(let editor, _): .editor(ObjectIdentifier(editor))
        case .place(let editor): .editor(ObjectIdentifier(editor))
        case .licenses: .licenses
        }
    }
}

extension NSTextContentType {
    /// A kind AutoFill has nothing for. A text field with no content type gets AutoFill
    /// when it takes focus: a suggestion panel below the field — empty for this app, and
    /// over the controls under it. Any type AutoFill doesn't fill keeps it away.
    static let noAutoFill = NSTextContentType(rawValue: "none")
}

/// Which pane the Settings window shows. A stored `preferenceTab` that no longer
/// exists shows the first, General (`SettingsPanes`).
///
/// Permissions sits right under General: without it nothing else works, so it is
/// the second place to look.
enum PreferenceTab: String, CaseIterable, Identifiable {
    case general, permissions, grid, margins, shortcuts, cornerPalette, ui, developer, about

    /// Where the pane shown is kept — the name earlier versions wrote; another name would forget
    /// the pane a user left open.
    static let storageKey = "preferenceTab"

    var id: String { rawValue }

    static let primary: [PreferenceTab] = [.general, .permissions, .grid, .margins, .shortcuts, .cornerPalette, .ui]
    static let secondary: [PreferenceTab] = [.developer, .about]

    var title: LocalizedStringKey {
        switch self {
        case .general:     "General"
        case .permissions: "Permissions"
        case .grid:        "Grid"
        case .margins:     "Margins"
        case .shortcuts:   "Shortcuts"
        case .cornerPalette: "Corner"
        case .ui:          "UI"
        case .developer:   "Developer"
        case .about:       "About"
        }
    }

    fileprivate var systemImage: String {
        switch self {
        case .general:     "gearshape.fill"
        case .permissions: "lock.fill"
        case .grid:        "rectangle.split.3x3.fill"
        case .margins:     "rectangle.center.inset.filled"
        case .shortcuts:   "command"
        case .cornerPalette: "rectangle.split.2x2.fill"
        case .ui:          "paintbrush.fill"
        case .developer:   "hammer.fill"
        case .about:       "info"
        }
    }

    fileprivate var iconColor: Color {
        switch self {
        case .general:     .blue
        case .permissions: .orange
        case .grid:        .green
        case .margins:     .indigo
        case .shortcuts:   .purple
        case .cornerPalette: .teal
        case .ui:          .pink
        case .developer:   .indigo
        case .about:       .gray
        }
    }
}

private struct PreferenceSidebarLabel: View {
    private let title: Text
    private let systemImage: String
    private let color: Color

    init(_ tab: PreferenceTab) {
        title = Text(tab.title)
        systemImage = tab.systemImage
        color = tab.iconColor
    }

    /// An extra pane brings an already localized title from its own string table.
    init(_ pane: ExtraPane) {
        title = Text(verbatim: pane.title)
        systemImage = pane.systemImage
        color = pane.color
    }

    var body: some View {
        Label {
            title
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(RoundedRectangle(cornerRadius: 5).fill(color.gradient))
        }
    }
}

// MARK: - General

/// App-level behavior and the hotkey that opens the panel, with the whole-settings
/// actions at the foot.
private struct GeneralPreferencePane: View {
    let extraFeature: (any ExtraFeature)?
    let settings: AppSettingsViewModel
    /// Where the panel's shortcut is recorded to.
    let layouts: LayoutShortcutStore
    let appName: String
    @Binding var sheet: SettingsSheet?

    var body: some View {
        VStack(spacing: 0) {
            settingsForm
            Divider()
            SettingsManagementSection(settings: settings, appName: appName, sheet: $sheet)
        }
    }

    private var settingsForm: some View {
        // Read here, so the recorder follows the keys as kept.
        let panelKeys = layouts.panelKeys
        return Form {
            Section {
                LaunchAtLoginToggle(settings: settings)
                // A feature from outside the repository adds its rows here; none without one.
                if let extraFeature {
                    extraFeature.generalRows()
                }
            } header: {
                Text("App")
            }

            // An empty recorder IS off — one control, one meaning.
            Section {
                KeyboardShortcuts.Recorder("Show Grid Panel", shortcut: Binding(
                    get: { panelKeys?.shortcut },
                    set: { layouts.setPanelKeys($0.map(ShortcutKeys.init)) }))
                    .shortcutValidation { layouts.panelKeysProblem(ShortcutKeys($0))?.refusal ?? .allow }
                    .keyboardShortcutsConflictPolicy(.appsOwn)
            } header: {
                Text("Shortcut")
            } footer: {
                Text("Opens the grid panel for the front window from anywhere; pressing it again closes the panel. Leave it empty to open the panel from the menu bar only.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - UI

/// Settings ▸ Developer: the **Developer mode** switch, with what the log is and what it is for under it, and — with it
/// on — the **Log**: **Always on top** (the log window's own, the same value its bar shows) and **Open Log Window**.
/// Turning developer mode off closes the log window and deletes the log.
private struct DeveloperPreferencePane: View {
    @Bindable var log: DeveloperLog
    let logWindow: LogWindow

    @AppStorage(LogWindow.alwaysOnTopKey) private var logWindowAlwaysOnTop = false

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $log.isRecording) {
                    Text("Developer mode")
                }
            } footer: {
                Text("While on, the app keeps a log of what it does, on this Mac only. To report a problem, you can save it from the log window and send it; turning this off deletes the log.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            if log.isRecording {
                Section {
                    Toggle(isOn: $logWindowAlwaysOnTop) {
                        Text("Always on top")
                    }
                    .help(Text("Keeps the log window above other apps' windows so nothing covers it."))
                    Button {
                        logWindow.show()
                    } label: {
                        Text("Open Log Window")
                    }
                } header: {
                    Text("Log")
                }
            }
        }
        .formStyle(.grouped)
    }
}

private struct UIPreferencePane: View {
    let interface: InterfaceSettingsViewModel
    let appName: String

    var body: some View {
        Form {
            // One category for both controls. The header names them rather than
            // reaching for a word that covers both: "Display" read as *monitor* in an
            // app that moves windows between monitors, and four of five translators
            // stopped on it.
            Section {
                LanguagePicker(interface: interface, appName: appName)
                AppearancePicker(interface: interface)
            } header: {
                Text("Language & Appearance")
            } footer: {
                Text("The base language is English. You can follow the system language or choose one yourself.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            // No "show in menu bar" toggle: clicking the icon is how the panel opens,
            // so hiding it would leave nothing to click. "Dock" stays a proper noun.
            Section {
                DockIconToggle(interface: interface)
            } header: {
                Text("Dock")
            } footer: {
                // What each way means — a note, not a warning: the menu-bar-only way is a fair choice,
                // it just behaves differently.
                Text("When on, the app appears in the Dock and the app switcher like any other app. When off, it appears only in the menu bar, but clicking any icon in the menu bar can send its open windows behind other apps' windows.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - About

private struct AboutPreferencePane: View {
    let extraFeature: (any ExtraFeature)?
    let appInfo: AppInfo
    @Binding var sheet: SettingsSheet?

    @Environment(\.openURL) private var openURL

    private var versionLine: String {
        String(localized: "Version \(appInfo.version) (build \(appInfo.build))")
    }

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            if let icon = NSImage(named: NSImage.applicationIconName) {
                Image(nsImage: icon).resizable().interpolation(.high).frame(width: 96, height: 96)
            }
            Text(appInfo.name).font(.system(size: 22, weight: .semibold))
            Text(versionLine).font(.callout).foregroundStyle(.secondary)

            // A feature from outside the repository first, then help, then licenses.
            VStack(spacing: 8) {
                if let extraFeature {
                    extraFeature.aboutButtons()
                }

                if let support = appInfo.supportPage {
                    Button {
                        openURL(support)
                    } label: {
                        Text("Support").frame(maxWidth: .infinity)
                    }
                }

                Button {
                    sheet = .licenses
                } label: {
                    Text("Open Source Licenses").frame(maxWidth: .infinity)
                }
            }
            .controlSize(.large).frame(width: 200).padding(.top, 8)

            Spacer()
            // With the copyright rather than in the button stack: a document to reach
            // for once, not an action. Opens in the UI language.
            VStack(spacing: 6) {
                if let privacy = appInfo.privacyPolicy {
                    Link("Privacy Policy", destination: privacy)
                        .font(.footnote)
                }
                // Same in every locale; `verbatim:` keeps it out of the catalog.
                if !appInfo.copyright.isEmpty {
                    Text(verbatim: appInfo.copyright)
                        .font(.footnote).foregroundStyle(.tertiary)
                }
            }
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The bundled `Resources/Licenses/Licenses-*.md` bodies (see `Licenses`).
private struct LicensesSheet: View {
    let appName: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Open Source Licenses").font(.title3.weight(.semibold))
                Spacer()
                Button("Close") { dismiss() }.keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 10)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Localizable chrome, kept out of the markdown files that hold
                    // the license bodies verbatim.
                    Text("\(appName) uses the following open source packages. Below is the original license each package publishes in its source repository.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    MarkdownView(markdown: Licenses.markdown)
                }
                .padding(20)
            }
        }
        .frame(width: 620, height: 540)
    }
}
