//
//  KeyboardShortcutsHotkeys.swift
//  WaffleKit — DataLayer
//
//  `HotkeyGateway` over the KeyboardShortcuts package. It keeps each slot's keys in
//  UserDefaults under `KeyboardShortcuts_<name>`, and registers them with Carbon's
//  `RegisterEventHotKey` — NOT an event tap, so no Input Monitoring is involved. The
//  settings' recorders are the package's own views, bound to the combinations this reads and
//  writes: what they record is kept here, by the package's own storage.
//

import AppKit
import Carbon
import Domain
import KeyboardShortcuts

@MainActor
public final class KeyboardShortcutsHotkeys: HotkeyGateway {
    public init() {}

    /// The package's name for `slot`.
    nonisolated static func name(for slot: ShortcutSlot) -> KeyboardShortcuts.Name {
        KeyboardShortcuts.Name(rawName(slot))
    }

    /// The names earlier versions kept the keys under — renaming one would drop the keys.
    nonisolated static func rawName(_ slot: ShortcutSlot) -> String {
        switch slot {
        case .gridPanel: "showGridPanel"
        case .layoutDraft: "layoutDraft"
        case .layout(let id): "layout-\(id.uuidString)"
        }
    }

    /// Where the package keeps a name's keys in UserDefaults.
    nonisolated static let storagePrefix = "KeyboardShortcuts_"

    /// Whether `key` holds recorded keys that belong in the settings file: the panel's and a
    /// layout's — not the editor's scratch recording, emptied whenever the editor closes.
    nonisolated static func isRecordedKeys(_ key: String) -> Bool {
        key.hasPrefix(storagePrefix) && key != storagePrefix + rawName(.layoutDraft)
    }

    public func keys(in slot: ShortcutSlot) -> Hotkey? {
        KeyboardShortcuts.getShortcut(for: Self.name(for: slot)).map {
            Hotkey(keyCode: $0.carbonKeyCode, modifiers: $0.carbonModifiers)
        }
    }

    /// As the package's recorder keeps what it records: the same stored form, and a slot being
    /// watched registered again.
    public func setKeys(_ keys: Hotkey?, in slot: ShortcutSlot) {
        KeyboardShortcuts.setShortcut(
            keys.map { KeyboardShortcuts.Shortcut(carbonKeyCode: $0.keyCode, carbonModifiers: $0.modifiers) },
            for: Self.name(for: slot))
    }

    public func keys(in slot: ShortcutSlot, match press: KeyPress) -> Bool {
        KeyboardShortcuts.getShortcut(for: Self.name(for: slot)) == Self.shortcut(of: press)
    }

    /// What `Shortcut(event:)` makes of a key press: its key code, and its modifiers without Fn.
    nonisolated static func shortcut(of press: KeyPress) -> KeyboardShortcuts.Shortcut {
        KeyboardShortcuts.Shortcut(
            KeyboardShortcuts.Key(rawValue: press.keyCode),
            modifiers: NSEvent.ModifierFlags(rawValue: press.modifierFlags).subtracting(.function))
    }

    public func copyKeys(from source: ShortcutSlot, to destination: ShortcutSlot) {
        KeyboardShortcuts.setShortcut(KeyboardShortcuts.getShortcut(for: Self.name(for: source)),
                                      for: Self.name(for: destination))
    }

    /// None of the names has keys of its own to go back to, so emptying one removes it.
    public func clearKeys(in slot: ShortcutSlot) {
        KeyboardShortcuts.setShortcut(nil, for: Self.name(for: slot))
    }

    public func watch(_ slot: ShortcutSlot, _ pressed: @escaping @MainActor () -> Void) {
        KeyboardShortcuts.onKeyDown(for: Self.name(for: slot)) { pressed() }
    }

    public func stopWatching(_ slot: ShortcutSlot) {
        KeyboardShortcuts.removeHandler(for: Self.name(for: slot))
    }

    /// Not one of macOS's own shortcuts (System Settings ▸ Keyboard ▸ Keyboard Shortcuts), and no
    /// other app holds them alone: registering them alone for a moment is refused
    /// (`eventHotKeyExistsErr`) while another app does. An app that registered them without holding
    /// them alone can't be told — macOS gives no way to. This app's own count as taken (macOS refuses
    /// the probe over them however they are held); the recorders pause them while they record, so they
    /// ask with those let go.
    public func isAvailable(_ keys: Hotkey) -> Bool {
        let shortcut = KeyboardShortcuts.Shortcut(carbonKeyCode: keys.keyCode, carbonModifiers: keys.modifiers)
        guard !shortcut.isTakenBySystem else { return false }
        var probe: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(keys.keyCode), UInt32(keys.modifiers),
                                         EventHotKeyID(signature: Self.probeSignature, id: 1),
                                         GetEventDispatcherTarget(), OptionBits(kEventHotKeyExclusive), &probe)
        if let probe {
            UnregisterEventHotKey(probe)
        }
        return status != OSStatus(eventHotKeyExistsErr)
    }

    /// The probe's own signature — "WFPR".
    private static let probeSignature: OSType = 0x5746_5052
}
