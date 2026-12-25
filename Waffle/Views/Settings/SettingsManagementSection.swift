//
//  SettingsManagementSection.swift
//  Waffle — Views / Settings
//
//  The foot of Settings ▸ General: Export Settings… · Import Settings… · Reset All
//  Settings…. What goes in the file, what a reset wipes and the relaunch after either
//  are `AppSettingsViewModel`'s; this shows the panels and the alerts.
//

import AppKit
import Presentation
import SwiftUI
import UniformTypeIdentifiers

struct SettingsManagementSection: View {
    let settings: AppSettingsViewModel
    let appName: String
    @Binding var sheet: SettingsSheet?

    @State private var failure: Failure?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Settings")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Button("Export Settings…") { exportSettings() }
                Button("Import Settings…") { importSettings() }
                Spacer()
                // A sheet rather than `.alert` — `ResetConfirmationSheet` says why.
                Button("Reset All Settings…") { confirmReset() }
                    .foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .alert(Text(failure?.title(appName: appName) ?? ""), isPresented: isShowingFailure, presenting: failure) { _ in
        } message: { failure in
            Text(failure.message(appName: appName))
        }
    }

    /// The settings file's type, from the extension the view model gives.
    private var settingsFileTypes: [UTType] {
        UTType(filenameExtension: settings.settingsFileExtension).map { [$0] } ?? []
    }

    private var isShowingFailure: Binding<Bool> {
        Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
    }

    private func confirmReset() {
        sheet = .resetConfirmation {
            settings.resetHold {
                // Close first, reset second: the sheet coming away is the only
                // immediate answer the hold gets, and none is left up at relaunch.
                sheet = nil
                Task {
                    if await !settings.resetAllSettings() { failure = .notRelaunched }
                }
            }
        }
    }

    private func exportSettings() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = settingsFileTypes
        panel.nameFieldStringValue = settings.exportFileName()
        guard panel.runModal() == .OK, let url = panel.url else { return }
        if case .couldNotSave(let reason) = settings.exportSettings(to: url) {
            failure = .couldNotSave(reason)
        }
    }

    /// Replaces the current settings with the chosen file's, then relaunches. A
    /// file that isn't this app's, or can't be read, changes nothing and says so.
    private func importSettings() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = settingsFileTypes
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        Task {
            switch await settings.importSettings(from: url) {
            case .done, .couldNotSave: break
            case .newerFormat: failure = .newerFormat
            case .notASettingsFile: failure = .notASettingsFile
            case .couldNotRead: failure = .couldNotRead
            case .notRelaunched: failure = .notRelaunched
            }
        }
    }

    /// Why a file wasn't written or read.
    private enum Failure {
        case notASettingsFile
        case couldNotRead
        case newerFormat
        /// Why the file wasn't written — put into the app's own words.
        case couldNotSave(SaveFailure)
        /// The settings changed but the app couldn't relaunch to read them.
        case notRelaunched

        func title(appName: String) -> String {
            switch self {
            case .notASettingsFile: String(localized: "This isn't a \(appName) settings file.")
            case .couldNotRead: String(localized: "The file couldn't be read.")
            case .newerFormat: String(localized: "This file is from a newer version of \(appName).")
            case .couldNotSave: String(localized: "The settings couldn't be saved.")
            case .notRelaunched: RelaunchFailureWords.title(appName: appName)
            }
        }

        func message(appName: String) -> String {
            switch self {
            case .notASettingsFile: String(localized: "Choose a file saved with Export Settings.")
            case .couldNotRead: String(localized: "Another app may be using it, or you may not have permission to open it.")
            case .newerFormat: String(localized: "Update \(appName), then import it again.")
            case .couldNotSave(let reason): SaveFailureWords.message(reason)
            case .notRelaunched: RelaunchFailureWords.message(appName: appName)
            }
        }
    }
}

/// Why a file the user chose couldn't be saved — exported settings, a copy of the log.
enum SaveFailureWords {
    static func message(_ failure: SaveFailure) -> String {
        switch failure {
        case .noPermission:
            String(localized: "You can't save to this location. You may not have permission, or it may be read-only. Choose another location.")
        case .outOfSpace:
            String(localized: "There isn't enough space on the disk. Free up some space or choose another location.")
        case .other:
            String(localized: "The file couldn't be written. Try saving it to another location.")
        }
    }
}

/// What the app says when it couldn't relaunch itself — after an import, a reset or a new language.
enum RelaunchFailureWords {
    static func title(appName: String) -> String {
        String(localized: "Couldn't restart \(appName).")
    }

    static func message(appName: String) -> String {
        String(localized: "Quit \(appName) and open it again.")
    }
}

/// The reset confirmation. **Hold to confirm**: Reset counts down in its own label —
/// how long, and that only a press lasting to zero resets anything, is `ResetHold`'s;
/// this tells it when the press starts and ends.
///
/// A sheet rather than `.alert`, and that is why it is a view of its own: alert
/// actions are drawn as NSAlert buttons, which report a finished click and nothing
/// else — no press to start on, no release to cancel on.
struct ResetConfirmationSheet: View {
    let appName: String

    @Environment(\.dismiss) private var dismiss
    /// Made once, when the sheet first comes up.
    @State private var hold: ResetHold
    /// Whether the button is being held.
    @State private var isHolding = false

    init(appName: String, hold: () -> ResetHold) {
        self.appName = appName
        _hold = State(initialValue: hold())
    }

    /// Taken from the widest state so a one-digit count doesn't shrink the button
    /// mid-press. The word differs in width between languages.
    private static let labelWidth: CGFloat = {
        let button = NSButton(title: String(localized: "Reset"), target: nil, action: nil)
        button.bezelStyle = .rounded
        return max(button.fittingSize.width - 24, 40).rounded(.up)
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Reset all settings?")
                .font(.headline)
            Text("Every setting returns to its default — your layouts and their shortcuts too — and \(appName) relaunches. This can't be undone.")
                .fixedSize(horizontal: false, vertical: true)
            Text("Hold Reset until the countdown ends.")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                resetButton
            }
            .padding(.top, 6)
        }
        .padding(20)
        .frame(width: 380)
        // The hold runs while the press lasts; ending the press — or the sheet going away —
        // cancels it.
        .task(id: isHolding) {
            if isHolding {
                await hold.hold()
            } else {
                hold.release()
            }
        }
    }

    private var resetButton: some View {
        Button {
            // Deliberately empty: a click that doesn't last does nothing.
        } label: {
            Group {
                if let remaining = hold.remaining {
                    Text(remaining, format: .number).monospacedDigit()
                } else {
                    Text("Reset")
                }
            }
            .frame(width: Self.labelWidth)
        }
        .buttonStyle(.borderedProminent)
        .tint(.red)
        // The button's own pressed look, drawn here: the press never reaches it (`pressArea`).
        .colorMultiply(Color(white: isHolding ? 0.93 : 1))
        .overlay { pressArea }
        // Named Reset whatever it shows; the count is its value, so it is read as it falls.
        // Pointer-only on purpose: SwiftUI buttons never join the focus ring in
        // Settings, so one button that answered the keyboard would invite a keyboard
        // user in and strand them.
        .accessibilityLabel(Text("Reset"))
        .accessibilityValue(hold.remaining.map { Text($0, format: .number) } ?? Text(verbatim: ""))
        .accessibilityHint(Text("Hold Reset until the countdown ends."))
    }

    /// Takes the press in the button's place, lying over it. On macOS 14 the button is an AppKit
    /// control whose own tracking keeps every mouse event until the release: a gesture on the button
    /// never saw the press.
    private var pressArea: some View {
        GeometryReader { proxy in
            Color.clear
                .contentShape(Rectangle())
                // The press STARTS here, not in the drag gesture: `DragGesture(minimumDistance: 0)`
                // reports nothing until the mouse moves, so a still press would never count.
                // `minimumDuration: .infinity` means `perform` never runs — the pressing
                // callback is the point.
                .onLongPressGesture(minimumDuration: .infinity, maximumDistance: .infinity) {
                } onPressingChanged: { pressing in
                    isHolding = pressing
                }
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        // Dragging off cancels, the way an ordinary button lets go of its
                        // press. `onPressingChanged` doesn't report that. Coming back doesn't
                        // resume.
                        .onChanged { value in
                            guard isHolding,
                                  !CGRect(origin: .zero, size: proxy.size).contains(value.location)
                            else { return }
                            isHolding = false
                        }
                        // Also taken here: this one arrives even when the mouse comes up
                        // outside the button.
                        .onEnded { _ in isHolding = false }
                )
        }
        .accessibilityHidden(true)
    }
}
