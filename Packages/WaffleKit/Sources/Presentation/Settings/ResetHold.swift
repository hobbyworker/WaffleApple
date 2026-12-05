//
//  ResetHold.swift
//  WaffleKit — Presentation / Settings
//
//  Reset All Settings is confirmed by holding: only a press that lasts until the count reaches zero
//  resets anything, so a slip of the mouse can't reach something that can't be undone. The wait is
//  handed in; the screen says when the press starts and ends, and draws the count.
//

import Observation

@MainActor
@Observable
public final class ResetHold {
    /// How long the press has to last.
    public let seconds = 5
    /// Seconds left while the press lasts — 0 once it lasted; nil while there is no press.
    public private(set) var remaining: Int?

    @ObservationIgnored private let sleep: @Sendable (Duration) async throws -> Void
    @ObservationIgnored private let confirm: @MainActor () -> Void

    init(sleep: @escaping @Sendable (Duration) async throws -> Void, confirm: @escaping @MainActor () -> Void) {
        self.sleep = sleep
        self.confirm = confirm
    }

    /// The press started: counts down a second at a time and confirms at zero. Ends early, confirming
    /// nothing, when the task it runs in is cancelled — the press ended.
    public func hold() async {
        remaining = seconds
        while let left = remaining {
            // At zero the count stays on 0 while what confirming does takes over.
            guard left > 0 else {
                confirm()
                return
            }
            do {
                try await sleep(.seconds(1))
            } catch {
                remaining = nil
                return
            }
            guard !Task.isCancelled else {
                remaining = nil
                return
            }
            remaining = left - 1
        }
    }

    /// The press ended before zero.
    public func release() {
        remaining = nil
    }
}
