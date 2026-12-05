//
//  SettingsTransfer.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  Export Settings… · Import Settings… · Reset All Settings…. An import and a reset relaunch the
//  app: the settings, the layouts and the registered hotkeys are read once per process, and a
//  relaunch is the only way everything sees the change. When the new copy can't be started, this
//  one reads the layouts again, so no old list in memory is written over the new one.
//

import Foundation

@MainActor
public final class SettingsTransfer {
    /// What became of an export or an import.
    public enum Outcome: Equatable, Sendable {
        case done
        /// The file isn't this app's settings file — nothing was changed.
        case notASettingsFile
        /// The file couldn't be read — no permission, another app holding it — so nothing was changed.
        case couldNotRead
        /// The file is from a newer version of the app — nothing was changed.
        case newerFormat
        /// The file couldn't be written, and why.
        case couldNotSave(FileWriteFailure)
        /// The file's settings are in, but the new copy couldn't be started — this one keeps running.
        case notRelaunched(RelaunchFailure)
    }

    private let archive: SettingsArchive
    private let files: UserFiles
    private let system: AppSystem
    private let layouts: LayoutShortcuts

    /// `layouts`: the saved layouts this process holds — read again when a relaunch fails.
    public init(archive: SettingsArchive, files: UserFiles, system: AppSystem, layouts: LayoutShortcuts) {
        self.archive = archive
        self.files = files
        self.system = system
        self.layouts = layouts
    }

    /// What a settings file carries: all of what the user set. What isn't a part — the Settings tab
    /// open last, the app's own bookkeeping, an editor's scratch keys — stays on this Mac.
    public nonisolated static let carried = SettingsPart.allCases

    /// The settings file's extension, without the dot.
    public var fileExtension: String { archive.fileExtension }

    public func export(to url: URL) -> Outcome {
        guard let data = archive.exportData(Self.carried) else { return .couldNotSave(.other) }
        do {
            try files.write(data, to: url)
            return .done
        } catch {
            return .couldNotSave(error)
        }
    }

    /// Replaces the current settings with the file's, then relaunches. A file that isn't this
    /// app's — or can't be read — changes nothing, and says which it was.
    public func importSettings(from url: URL) async -> Outcome {
        guard let data = files.read(from: url) else { return .couldNotRead }
        do throws(SettingsImportError) {
            // The file takes the place of what was set, not a part of it: what it leaves out goes
            // back to its default rather than keeping what this Mac had.
            try archive.importData(data, taking: Self.carried, clearing: Self.carried)
        } catch {
            switch error {
            case .newerFormat: return .newerFormat
            case .notASettingsFile: return .notASettingsFile
            }
        }
        guard let failure = await system.relaunch() else { return .done }
        layouts.reload()
        return .notRelaunched(failure)
    }

    /// Every setting back to its default — the layouts and their keys too — then a relaunch. Opening
    /// at login lives in a system service, not among the settings, and stays. Why not relaunched,
    /// when the new copy couldn't be started.
    public func resetAll() async -> RelaunchFailure? {
        archive.removeAll()
        guard let failure = await system.relaunch() else { return nil }
        layouts.reload()
        return failure
    }
}
