//
//  MenuBarModel.swift
//  WaffleKit — Presentation
//
//  What the menu-bar item shows: which picture, whether the Dock icon carries a badge, and whether
//  the menu offers the permission. Decided from the permission and from whether the app's icons are
//  marked — a feature from outside this repository may ask for that; the screen words and draws.
//

/// The menu-bar item's picture.
public enum MenuBarIcon: Sendable {
    case normal
    /// The icons are marked: something waits for the user to look at it.
    case marked
    /// The app can't move windows until it is given the permission.
    case permissionMissing
}

@MainActor
public final class MenuBarModel {
    private let accessibility: AccessibilityMonitor

    public init(accessibility: AccessibilityMonitor) {
        self.accessibility = accessibility
    }

    /// A missing permission comes first: until it is given, nothing the app does works.
    public func icon(marked: Bool) -> MenuBarIcon {
        if !accessibility.isTrusted { return .permissionMissing }
        return marked ? .marked : .normal
    }

    /// The Dock icon carries a badge while the icons are marked, whatever the permission.
    public func showsDockBadge(marked: Bool) -> Bool {
        marked
    }

    /// The menu offers the permission only while it is missing.
    public var showsPermissionItem: Bool { !accessibility.isTrusted }
}
