//
//  AppSettingsViewModel.swift
//  WaffleKit — Presentation / Settings
//
//  Settings ▸ General where it reaches outside the app: opening at login, and export · import ·
//  reset of all settings. The screens show the switch, the panels and the alerts; what the
//  system is asked, and what a settings file may bring in, is the Domain's.
//

import Domain
import Foundation

@MainActor
public final class AppSettingsViewModel {
    private let launchAtLogin: LaunchAtLogin
    private let transfer: SettingsTransfer
    /// The app's name as a file name — what an exported file's name starts with.
    private let fileName: String
    /// The clock, and the time zone the moment is written in — the composition root's.
    private let now: () -> Date
    private let timeZone: TimeZone
    private let sleep: @Sendable (Duration) async throws -> Void
    /// Where exports, imports and resets are written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    public init(launchAtLogin: LaunchAtLogin, transfer: SettingsTransfer, fileName: String,
                now: @escaping () -> Date, timeZone: TimeZone, sleep: @escaping @Sendable (Duration) async throws -> Void) {
        self.launchAtLogin = launchAtLogin
        self.transfer = transfer
        self.fileName = fileName
        self.now = now
        self.timeZone = timeZone
        self.sleep = sleep
    }

    // MARK: - Login

    /// Whether the app opens at login — the system's answer, read each time.
    public var launchesAtLogin: Bool { launchAtLogin.isOn }

    /// Asks the system. False when it refuses: the switch then shows what it holds.
    public func setLaunchesAtLogin(_ on: Bool) -> Bool {
        launchAtLogin.set(on)
    }

    // MARK: - All settings

    /// What became of an export or an import.
    public enum SettingsFileOutcome: Equatable, Sendable {
        case done
        /// The file isn't this app's settings file — nothing was changed.
        case notASettingsFile
        /// The file couldn't be read — nothing was changed.
        case couldNotRead
        /// The file is from a newer version of the app — nothing was changed.
        case newerFormat
        /// The file couldn't be written, and why.
        case couldNotSave(SaveFailure)
        /// The file's settings are in, but the app couldn't relaunch — quitting and opening it again does.
        case notRelaunched

        init(_ outcome: SettingsTransfer.Outcome) {
            switch outcome {
            case .done: self = .done
            case .notASettingsFile: self = .notASettingsFile
            case .couldNotRead: self = .couldNotRead
            case .newerFormat: self = .newerFormat
            case .couldNotSave(let failure): self = .couldNotSave(SaveFailure(failure))
            case .notRelaunched: self = .notRelaunched
            }
        }
    }

    /// The name the save panel offers for an export made now: timestamped, so exports don't overwrite
    /// each other and sort by date — year, month, day, hour, minute, second, in the Gregorian calendar
    /// and Western digits whatever the language. Latin — it is an identifier, like the app's file name.
    public func exportFileName() -> String {
        "\(fileName)-settings-\(FileNameStamp.of(now(), in: timeZone)).\(transfer.fileExtension)"
    }

    /// The settings file's extension, without the dot — for the save and open panels.
    public var settingsFileExtension: String { transfer.fileExtension }

    public func exportSettings(to url: URL) -> SettingsFileOutcome {
        let outcome = SettingsFileOutcome(transfer.export(to: url))
        developerLog? { [.settingsExported(outcome)] }
        return outcome
    }

    /// Replaces the current settings with the file's, then relaunches. A file that isn't
    /// this app's changes nothing. `.notRelaunched`: the screen tells the user to quit and open it.
    public func importSettings(from url: URL) async -> SettingsFileOutcome {
        let result = await transfer.importSettings(from: url)
        let outcome = SettingsFileOutcome(result)
        // The imported settings decide whether these are kept: developer mode is one of them.
        developerLog? {
            switch result {
            case .done: [.settingsImported(.done), .relaunching(.importedSettings)]
            case .notRelaunched(let failure):
                [.settingsImported(.done), .relaunching(.importedSettings),
                 .relaunchFailed(domain: failure.domain, code: failure.code)]
            default: [.settingsImported(outcome)]
            }
        }
        return outcome
    }

    /// Every setting back to its default — the layouts and their keys too — then a relaunch. False
    /// when the app couldn't relaunch: the screen tells the user to quit and open it.
    public func resetAllSettings() async -> Bool {
        // Written first: the reset turns developer mode off — nothing after it is kept, and the next launch deletes the log.
        developerLog? { [.settingsReset] }
        return await transfer.resetAll() == nil
    }

    /// The hold that confirms Reset All Settings; `confirmed` runs once it lasted.
    public func resetHold(confirmed: @escaping @MainActor () -> Void) -> ResetHold {
        ResetHold(sleep: sleep, confirm: confirmed)
    }
}
