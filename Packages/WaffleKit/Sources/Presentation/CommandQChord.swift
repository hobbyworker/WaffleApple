//
//  CommandQChord.swift
//  WaffleKit — Presentation
//
//  ⌘Q as the app takes it: the front window closes and the app keeps running in the menu bar —
//  quitting is the menu's Quit, which shows no ⌘Q. Which key presses are ⌘Q is decided here, away
//  from the keyboard events, so it is tested without the app. The screen watches the keys and
//  closes the window.
//

public enum CommandQChord {
    /// The modifiers that make chords — the ones compared. Caps Lock, fn and the keypad flag are
    /// not among them: with Caps Lock on, ⌘Q is still ⌘Q.
    public struct Modifiers: OptionSet, Hashable, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let command = Modifiers(rawValue: 1 << 0)
        public static let shift = Modifiers(rawValue: 1 << 1)
        public static let option = Modifiers(rawValue: 1 << 2)
        public static let control = Modifiers(rawValue: 1 << 3)
    }

    /// The Q key's position on an ANSI keyboard (`kVK_ANSI_Q`) — a frozen virtual key code.
    public static let qKeyCode: UInt16 = 0x0C

    /// Exactly ⌘ — no ⇧, ⌥ or ⌃ along, so ⇧⌘Q, ⌥⌘Q and ⌃⌘Q stay whoever's they are — and Q. The
    /// character typed decides: a Latin layout's Q is wherever that layout puts it (Dvorak's too).
    /// Only when an input source turned the key into a letter that isn't ASCII at all — ㅂ under a
    /// Korean one, й under a Russian one — does the key's position decide.
    public static func matches(modifiers: Modifiers, typed: String, keyCode: UInt16) -> Bool {
        guard modifiers == [.command] else { return false }
        if typed.unicodeScalars.first?.isASCII != true { return keyCode == qKeyCode }
        return typed.lowercased() == "q"
    }
}
