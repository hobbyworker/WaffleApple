//
//  MacAppSystem.swift
//  WaffleKit — DataLayer
//
//  The app's place in macOS: the login item (`SMAppService.mainApp` — the service is the
//  truth, not a stored setting), the Dock icon (the activation policy), the languages and the
//  layout direction AppKit reads at launch, and relaunching — after the in-app language choice
//  changes, `AppleLanguages` and `CFBundleDisplayName` are resolved once at launch; an import or a
//  reset relaunches for the same reason.
//

import AppKit
import Domain
import ServiceManagement

@MainActor
public final class MacAppSystem: AppSystem {
    /// Where AppKit reads the languages and the layout direction — the app's own settings.
    private let defaults: UserDefaults

    /// What a relaunch hands the new copy, so it knows it was started by one.
    public static let relaunchArgument = "--relaunch"

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public var launchesAtLogin: Bool {
        SMAppService.mainApp.status == .enabled
    }

    public func setLaunchesAtLogin(_ on: Bool) -> Bool {
        do {
            if on {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return true
        } catch {
            return false
        }
    }

    public func showDockIcon(_ shows: Bool) {
        NSApp.setActivationPolicy(shows ? .regular : .accessory)
    }

    public func setPreferredLanguages(_ codes: [String]?) {
        if let codes {
            defaults.set(codes, forKey: SettingKeys.appleLanguages)
        } else {
            defaults.removeObject(forKey: SettingKeys.appleLanguages)
        }
    }

    /// AppKit lays the app out right to left only with `AppleTextDirection` on, and reads it once,
    /// the first time it asks for the direction.
    public func setRightToLeftLayout(_ on: Bool) {
        if on {
            defaults.set(true, forKey: SettingKeys.textDirection)
        } else {
            defaults.removeObject(forKey: SettingKeys.textDirection)
        }
    }

    /// The relaunch argument this process was given, and the open event AppKit is handling — read while the app finishes
    /// launching, the only time the system tells.
    public var thisLaunch: LaunchFacts {
        let openEvent: LaunchOpenEvent
        if let event = NSAppleEventManager.shared().currentAppleEvent {
            openEvent = event.eventID == kAEOpenApplication
                ? .openApplication(markedAsLoginItem:
                    event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem)
                : .other
        } else {
            openEvent = .absent
        }
        return LaunchFacts(isRelaunch: ProcessInfo.processInfo.arguments.contains(Self.relaunchArgument),
                           openEvent: openEvent)
    }

    public func relaunch() async -> RelaunchFailure? {
        let url = Bundle.main.bundleURL
        let config = NSWorkspace.OpenConfiguration()
        // Without this, Launch Services just activates the running instance.
        config.createsNewApplicationInstance = true
        config.arguments = [Self.relaunchArgument]
        let failure = await withCheckedContinuation { (done: CheckedContinuation<RelaunchFailure?, Never>) in
            NSWorkspace.shared.openApplication(at: url, configuration: config) { _, error in
                done.resume(returning: error.map { RelaunchFailure(domain: ($0 as NSError).domain, code: ($0 as NSError).code) })
            }
        }
        // Quit only once the new instance is up, or the app never comes back.
        if failure == nil { NSApp.terminate(nil) }
        return failure
    }
}
