//
//  SettingsWatch.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  What watching the settings gives back: the watch itself, kept until it is cancelled. The
//  settings use cases hand it on, so a screen can stop watching without knowing what keeps the
//  settings. What keeps them says what cancelling does.
//

@MainActor
public final class SettingsWatch {
    private var stop: (@MainActor () -> Void)?

    public init(cancel: @escaping @MainActor () -> Void) {
        stop = cancel
    }

    /// Stops the watch. Once is enough; again does nothing.
    public func cancel() {
        stop?()
        stop = nil
    }
}
