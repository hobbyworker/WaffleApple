//
//  DeveloperLogBook.swift
//  WaffleKit — Domain / UseCases
//
//  The developer log's lines, kept between launches while developer mode is on, and a copy saved where the user
//  chose.
//

import Foundation

/// The developer log's lines, kept between launches while developer mode is on, and a copy saved where the user chose.
///
/// The log names the apps whose windows were moved, so it exists only while the user wants it: nothing is kept with
/// developer mode off, turning it off deletes what was kept, and only the latest `capacity` lines stay. It leaves the
/// computer only as a copy the user saves.
@MainActor
public final class DeveloperLogBook {
    /// How many of the latest lines are kept.
    public let capacity: Int

    private let store: DeveloperLogStore
    private let settings: SettingsRepository

    /// - Parameter capacity: how many of the latest lines are kept — ten thousand, a test's handful.
    public init(store: DeveloperLogStore, settings: SettingsRepository, capacity: Int = 10_000) {
        self.store = store
        self.settings = settings
        self.capacity = capacity
    }

    /// Developer mode — off until the user turns it on.
    public var isRecording: Bool {
        settings.bool(.developerMode) ?? false
    }

    /// Keeps the choice. Turning it off deletes every line kept.
    public func setRecording(_ isOn: Bool) {
        settings.set(isOn, for: .developerMode)
        if !isOn {
            store.clear()
        }
    }

    /// The latest lines kept, oldest first. With developer mode off there are none — a log left from while it was on
    /// (an import or a reset turned it off, which a relaunch reads) is deleted here.
    public func load() -> [DeveloperLogEntry] {
        guard isRecording else {
            store.clear()
            return []
        }
        return Array(store.load().suffix(capacity))
    }

    /// Keeps `entries` while developer mode is on; with it off they are dropped.
    public func append(_ entries: [DeveloperLogEntry]) {
        guard isRecording, !entries.isEmpty else { return }
        store.append(entries, keepingLast: capacity)
    }

    public func clear() {
        store.clear()
    }

    /// The filename extension a saved copy takes.
    public var copyFileExtension: String {
        store.copyFileExtension
    }

    /// Saves `entries` to a file the user chose, in the copy's form.
    public func saveCopy(_ entries: [DeveloperLogEntry], to url: URL) throws(FileWriteFailure) {
        try store.saveCopy(entries, to: url)
    }
}
