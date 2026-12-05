//
//  Hotkeys.swift
//  WaffleKit — Domain / Repositories
//
//  The key combinations the user records, and the hotkeys they make. A system service keeps
//  them, each in a slot of its own — not among the layouts — and registers them under the same
//  name. What a slot is called there is the service's business.
//

/// A key pressed with the modifier keys held, as the keyboard and the system report them. The
/// Domain doesn't read it: it only asks the hotkey service whether it is a slot's combination.
public struct KeyPress: Hashable, Sendable {
    public let keyCode: Int
    public let modifierFlags: UInt

    public init(keyCode: Int, modifierFlags: UInt) {
        self.keyCode = keyCode
        self.modifierFlags = modifierFlags
    }
}

@MainActor
public protocol HotkeyGateway: AnyObject {
    /// The combination in `slot`; nil when there is none.
    func keys(in slot: ShortcutSlot) -> Hotkey?
    /// Puts `keys` — or none — in `slot`. A slot being watched goes on working with the new keys.
    func setKeys(_ keys: Hotkey?, in slot: ShortcutSlot)
    /// Whether `press` is the combination in `slot`.
    func keys(in slot: ShortcutSlot, match press: KeyPress) -> Bool
    /// Puts `source`'s keys — or none — in `destination`.
    func copyKeys(from source: ShortcutSlot, to destination: ShortcutSlot)
    /// Empties `slot`.
    func clearKeys(in slot: ShortcutSlot)
    /// Calls `pressed` whenever `slot`'s keys go down, in any app, until `stopWatching(_:)`.
    /// Not an event tap: it needs no permission.
    func watch(_ slot: ShortcutSlot, _ pressed: @escaping @MainActor () -> Void)
    func stopWatching(_ slot: ShortcutSlot)
    /// Whether `keys` are free — false when macOS's own shortcuts or another app hold them, as far as
    /// macOS lets an app tell (an app that holds them without claiming them alone can't be told). This
    /// app's own count as taken: the recorders ask while they have let go of them.
    func isAvailable(_ keys: Hotkey) -> Bool
}
