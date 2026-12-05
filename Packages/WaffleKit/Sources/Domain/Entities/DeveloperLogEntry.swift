//
//  DeveloperLogEntry.swift
//  WaffleKit — Domain / Entities
//
//  One line of the developer log.
//

import Foundation

/// One line of the developer log. What is kept is the time and the message; a row's identity on screen is the log
/// window's (`DeveloperLogRow` in Presentation).
public struct DeveloperLogEntry: Equatable, Sendable {
    public let timestamp: Date
    public let message: String

    public init(timestamp: Date, message: String) {
        self.timestamp = timestamp
        self.message = message
    }
}
