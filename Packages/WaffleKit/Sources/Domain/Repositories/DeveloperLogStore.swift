//
//  DeveloperLogStore.swift
//  WaffleKit — Domain / Repositories
//
//  Where the developer log is kept between launches, and the form of a copy saved where the user chose.
//

import Foundation

/// Where the developer log is kept between launches, and the form of a copy saved where the user chose.
@MainActor
public protocol DeveloperLogStore: AnyObject {
    /// Every line kept so far, oldest first. Lines that can't be read are skipped.
    func load() -> [DeveloperLogEntry]
    /// Keeps `entries` after the lines kept so far, then no more than the latest `limit` lines: the oldest go first.
    func append(_ entries: [DeveloperLogEntry], keepingLast limit: Int)
    func clear()
    /// The filename extension a saved copy takes.
    var copyFileExtension: String { get }
    /// Saves `entries` to `url`, a file the user chose — a copy for a person to read, in a form of its own.
    func saveCopy(_ entries: [DeveloperLogEntry], to url: URL) throws(FileWriteFailure)
}
