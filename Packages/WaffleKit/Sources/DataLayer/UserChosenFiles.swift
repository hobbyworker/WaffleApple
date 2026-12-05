//
//  UserChosenFiles.swift
//  WaffleKit — DataLayer
//
//  `UserFiles` — the files the user picks in a save or open panel. The app isn't
//  sandboxed, so the picked path is simply written or read. A write that fails says why as the
//  Domain's `FileWriteFailure`, never as the system's sentence.
//

import Domain
import Foundation

public struct UserChosenFiles: UserFiles {
    public init() {}

    public func write(_ data: Data, to url: URL) throws(FileWriteFailure) {
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw Self.failure(error)
        }
    }

    /// What the system's error means for the user: the place refuses it, the disk is full, or else.
    static func failure(_ error: any Error) -> FileWriteFailure {
        switch (error as? CocoaError)?.code {
        case .fileWriteNoPermission?, .fileWriteVolumeReadOnly?: .noPermission
        case .fileWriteOutOfSpace?: .outOfSpace
        default: .other
        }
    }

    public func read(from url: URL) -> Data? {
        try? Data(contentsOf: url)
    }
}
