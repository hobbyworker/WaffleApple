//
//  SaveFailure.swift
//  WaffleKit — Presentation
//
//  Why a file the user chose couldn't be saved — exported settings, a copy of the log — for the screen to say.
//

import Domain

public enum SaveFailure: Sendable, Equatable {
    /// The location refuses it — no permission, or a read-only volume.
    case noPermission
    /// The disk has no room for it.
    case outOfSpace
    case other

    init(_ failure: FileWriteFailure) {
        switch failure {
        case .noPermission: self = .noPermission
        case .outOfSpace: self = .outOfSpace
        case .other: self = .other
        }
    }
}
