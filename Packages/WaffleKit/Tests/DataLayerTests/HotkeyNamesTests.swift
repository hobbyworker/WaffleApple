import AppKit
import Carbon
import Domain
import Foundation
import Testing
import DataLayer

/// 단축키가 놓이는 이름 — 앞선 판들이 쓴 그대로 — 과 그 꼴. 녹음 칸이 건넨 키는 KeyboardShortcuts 가 자기 이름으로
/// 녹음할 때와 같은 자리에 같은 꼴로 놓인다. 설정 파일이 무엇을 실어 가는지는 `SettingsArchiveTests` 가 본다.
///
/// 라이브러리는 `UserDefaults.standard` 에만 쓴다. 층 시험의 `.standard` 는 시험 실행 도구의 도메인이라 앱의 도메인이 아니다.
/// 시험마다 정해 둔 키만 쓰고, 시작할 때와 끝날 때 그 키를 지운다 — 죽은 실행이 남긴 값은 다음 실행이 지운다.
@MainActor
struct HotkeyNamesTests {
    private static func clear(_ name: String) {
        UserDefaults.standard.removeObject(forKey: "KeyboardShortcuts_" + name)
    }

    /// 아무도 쥐지 않은 ⌃⌥⇧⌘F 키 — 시험이 도는 Mac 의 다른 앱이 몇 개를 쥐고 있을 수 있어 어댑터가 아니라 macOS 에 물어 고른다.
    private static func freeKeys() -> Hotkey? {
        let modifiers = cmdKey | shiftKey | optionKey | controlKey
        let keyCodes = [kVK_F19, kVK_F18, kVK_F20, kVK_F17, kVK_F16, kVK_F15, kVK_F14, kVK_F13]
        let free = keyCodes.first { keyCode in
            var held: EventHotKeyRef?
            let status = RegisterEventHotKey(UInt32(keyCode), UInt32(modifiers), EventHotKeyID(signature: 0x5445_5354, id: 2),
                                             GetEventDispatcherTarget(), OptionBits(kEventHotKeyExclusive), &held)
            if let held {
                UnregisterEventHotKey(held)
            }
            return status == noErr
        }
        return free.map { Hotkey(keyCode: $0, modifiers: modifiers) }
    }

    @Test
    func theSlotsKeepTheNamesEarlierVersionsUsed() throws {
        let id = try #require(UUID(uuidString: "0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9"))
        let hotkeys = KeyboardShortcutsHotkeys()
        let keys = Hotkey(keyCode: 123, modifiers: 6144)   // ⌃⌥←
        let slots: [(ShortcutSlot, String)] = [(.gridPanel, "showGridPanel"), (.layoutDraft, "layoutDraft"),
                                               (.layout(id), "layout-0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9")]
        for (slot, name) in slots {
            let key = "KeyboardShortcuts_" + name
            Self.clear(name)
            defer { Self.clear(name) }

            hotkeys.setKeys(keys, in: slot)
            let stored = try #require(UserDefaults.standard.string(forKey: key), "\(name)")
            let shape = try #require(try JSONSerialization.jsonObject(with: Data(stored.utf8)) as? [String: Int])
            #expect(shape == ["carbonKeyCode": 123, "carbonModifiers": 6144])
            #expect(hotkeys.keys(in: slot) == keys)

            hotkeys.setKeys(nil, in: slot)
            #expect(UserDefaults.standard.object(forKey: key) == nil)
            #expect(hotkeys.keys(in: slot) == nil)
        }
    }

    /// 패널 안에서 누른 키가 칸의 키인가 — 녹음 칸이 누름을 읽는 그대로다: 키 코드와, Fn 을 뺀 조합키. 화살표 키에 macOS 가 함께
    /// 다는 Fn · 숫자 패드의 표시는 보지 않는다.
    @Test
    func aKeyPressMatchesASlotsKeysAsTheRecorderReadsIt() throws {
        let id = try #require(UUID(uuidString: "00000000-0000-4000-8000-0000000000A2"))
        let hotkeys = KeyboardShortcutsHotkeys()
        let slot = ShortcutSlot.layout(id)
        Self.clear("layout-" + id.uuidString)
        defer { hotkeys.setKeys(nil, in: slot) }
        hotkeys.setKeys(Hotkey(keyCode: 123, modifiers: 6144), in: slot)   // ⌃⌥←
        let controlOption: NSEvent.ModifierFlags = [.control, .option]
        #expect(hotkeys.keys(in: slot, match: KeyPress(keyCode: 123, modifierFlags: controlOption.rawValue)))
        #expect(hotkeys.keys(in: slot, match: KeyPress(keyCode: 123,
                                                       modifierFlags: controlOption.union([.function, .numericPad]).rawValue)))
        #expect(!hotkeys.keys(in: slot, match: KeyPress(keyCode: 123, modifierFlags: NSEvent.ModifierFlags.control.rawValue)))
        #expect(!hotkeys.keys(in: slot, match: KeyPress(keyCode: 124, modifierFlags: controlOption.rawValue)))
    }

    /// 다른 앱이 홀로 쥔 조합은 쓸 수 없다고 읽는다 — 그 조합을 잠깐 홀로 등록해 보면 macOS 가 거절한다. 여기서는 이 시험이 그
    /// 다른 앱처럼 쥔다(다른 프로세스가 쥐어도 같다 — 따로 재 봤다). 아무도 쥐지 않은 조합은 쓸 수 있다.
    @Test
    func keysAnotherAppHoldsAloneAreNotAvailable() throws {
        let hotkeys = KeyboardShortcutsHotkeys()
        let keys = try #require(Self.freeKeys())
        #expect(hotkeys.isAvailable(keys))
        var held: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(keys.keyCode), UInt32(keys.modifiers), EventHotKeyID(signature: 0x5445_5354, id: 1),
                                         GetEventDispatcherTarget(), OptionBits(kEventHotKeyExclusive), &held)
        #expect(status == noErr)
        #expect(!hotkeys.isAvailable(keys))
        if let held {
            UnregisterEventHotKey(held)
        }
        #expect(hotkeys.isAvailable(keys))
    }

    /// 이 앱이 쥔 조합도 쓸 수 없다고 읽는다 — 라이브러리가 홀로 쥐지 않고 등록해도 같은 프로세스의 것은 macOS 가 거절한다.
    /// 녹음 칸은 녹음하는 동안 라이브러리가 그것을 놓은 뒤에 묻는다. 놓으면 다시 쓸 수 있다.
    @Test
    func keysThisAppHoldsCountAsTaken() throws {
        let id = try #require(UUID(uuidString: "00000000-0000-4000-8000-0000000000A4"))
        let hotkeys = KeyboardShortcutsHotkeys()
        let slot = ShortcutSlot.layout(id)
        let keys = try #require(Self.freeKeys())
        Self.clear("layout-" + id.uuidString)
        defer {
            hotkeys.stopWatching(slot)
            hotkeys.setKeys(nil, in: slot)
        }
        hotkeys.setKeys(keys, in: slot)
        #expect(hotkeys.isAvailable(keys))
        hotkeys.watch(slot) {}
        #expect(!hotkeys.isAvailable(keys))
        hotkeys.stopWatching(slot)
        #expect(hotkeys.isAvailable(keys))
    }
}
