//
//  Hotkey.swift
//  WaffleKit — Domain / Entities
//
//  A key combination, where one is kept, and who has one already. The combination is in the hotkey service's own
//  numbers — macOS's key code and its hotkey modifiers. The Domain keeps them, compares them and
//  hands them on; it doesn't read them. How one is written down — in the settings, on the screen —
//  is the outer layers' business.
//

import Foundation

/// A key with the modifier keys held, as macOS's hotkeys take it.
public struct Hotkey: Hashable, Sendable {
    public let keyCode: Int
    public let modifiers: Int

    public init(keyCode: Int, modifiers: Int) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }
}

/// Where a key combination is kept. A layout's keys are kept in a slot of its id, so renaming the
/// layout keeps them and deleting it drops them.
public enum ShortcutSlot: Hashable, Sendable {
    /// Opens and closes the grid panel from anywhere. Empty until the user records keys: an
    /// unasked-for global hotkey collides with the user's own.
    case gridPanel
    /// The layout editor's recording. What is recorded is kept the moment it is recorded, so the
    /// editor records here and Save copies it to the layout — Cancel cancels.
    case layoutDraft
    case layout(UUID)
}

/// Who has a key combination already. Whether the app's own menu has it is the recorder's to ask.
public enum ShortcutConflict: Hashable, Sendable {
    /// The grid panel's own shortcut.
    case gridPanel
    /// Another layout, by its name.
    case layout(name: String)
    /// macOS's own shortcuts, or another app.
    case otherApp
}
