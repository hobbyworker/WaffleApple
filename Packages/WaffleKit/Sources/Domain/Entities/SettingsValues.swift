//
//  SettingsValues.swift
//  WaffleKit — Domain / Entities
//
//  Values the settings are kept as beyond a number or a switch: the appearance, the language, why a
//  settings file was refused, and why one couldn't be written.
//

/// Light, dark or the system's, for the app's own windows.
public enum Appearance: CaseIterable, Sendable {
    case system, light, dark
}

/// The language the app's interface is in: the system's, or one the user chose in the app.
public enum LanguageChoice: Hashable, Sendable {
    case followSystem
    /// A language code ("ko", "pt-BR") — one the app may not have.
    case language(String)
}

/// Why a settings file wasn't taken in. Nothing was changed.
public enum SettingsImportError: Error, Equatable, Sendable {
    /// Not a settings file, or not one of this app's.
    case notASettingsFile
    /// Written by a newer version, in a form this one may not read right.
    case newerFormat
}

/// Why a relaunch didn't start the new copy — the system's error, its domain and code. The copy that asked keeps running.
public struct RelaunchFailure: Error, Equatable, Sendable {
    public let domain: String
    public let code: Int

    public init(domain: String, code: Int) {
        self.domain = domain
        self.code = code
    }
}

/// What the app can see of how it started this time, read as it finishes launching. What it means is the Presentation's
/// (`LaunchKind.of`).
public struct LaunchFacts: Equatable, Sendable {
    /// A relaunch started this copy — it hands the new copy an argument.
    public let isRelaunch: Bool
    /// The open event the system is handling as the app finishes launching.
    public let openEvent: LaunchOpenEvent

    public init(isRelaunch: Bool, openEvent: LaunchOpenEvent) {
        self.isRelaunch = isRelaunch
        self.openEvent = openEvent
    }
}

/// The open event macOS is handling as the app finishes launching, as far as telling how it started goes.
public enum LaunchOpenEvent: Equatable, Sendable {
    /// None — how macOS opens a login item.
    case absent
    /// "Open application" — what opening the app by hand sends; `markedAsLoginItem` where the older login items said so.
    case openApplication(markedAsLoginItem: Bool)
    /// Any other — opening documents, say.
    case other
}

/// A list as it was kept: what of it could be read, and whether something kept couldn't be — the whole list, or some of
/// its elements (a form this version doesn't know, or one changed by hand). What couldn't be read is kept aside before the
/// list is written again, so it is never lost to the write.
public struct KeptList<Element: Sendable>: Sendable {
    public let elements: [Element]
    public let hasUnreadable: Bool

    public init(elements: [Element], hasUnreadable: Bool) {
        self.elements = elements
        self.hasUnreadable = hasUnreadable
    }
}

extension KeptList: Equatable where Element: Equatable {}

/// Why a file couldn't be written — a reason, not the system's sentence: the screens say it.
public enum FileWriteFailure: Error, Equatable, Sendable {
    /// The location refuses it — no permission, or a read-only volume.
    case noPermission
    /// The disk has no room for it.
    case outOfSpace
    /// Anything else.
    case other
}
