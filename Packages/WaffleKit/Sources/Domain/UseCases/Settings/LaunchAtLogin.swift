//
//  LaunchAtLogin.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  Opening the app at login. The system is the source of truth, not a stored setting: it is
//  asked each time, and it may refuse.
//

@MainActor
public final class LaunchAtLogin {
    private let system: AppSystem

    public init(system: AppSystem) {
        self.system = system
    }

    public var isOn: Bool {
        system.launchesAtLogin
    }

    /// Asks the system. False when it refuses — `isOn` then still says what it holds.
    @discardableResult
    public func set(_ on: Bool) -> Bool {
        system.setLaunchesAtLogin(on)
    }

    /// How this launch started, as the system tells it — whether it was at login is told with `isOn`.
    public var thisLaunch: LaunchFacts {
        system.thisLaunch
    }
}
