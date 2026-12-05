import DataLayer
import Foundation
import PortFakes
import Testing

/// 밖에서 온 칸이 두는 값 — 칸이 목록으로 댄 이름만 앱의 설정에 열린다. 그 밖의 키와 앱의 키는 읽지도 쓰지도 못한다.
@MainActor
struct PaneValuesTests {
    /// 칸의 키는 그대로 — 그 이름 아래 문자열 하나다.
    @Test
    func aPanesOwnKeyIsKeptAsItWas() {
        withScratchDefaults { defaults, _ in
            let values = UserDefaultsPaneValues(keys: ["pane.message", "pane.asks", "pane.count"], defaults: defaults)
            #expect(values.string(forKey: "pane.message") == nil)
            values.setString("hi", forKey: "pane.message")
            #expect(defaults.object(forKey: "pane.message") as? String == "hi")
            #expect(values.string(forKey: "pane.message") == "hi")
            values.setBool(false, forKey: "pane.asks")
            values.setInt(3, forKey: "pane.count")
            #expect(values.bool(forKey: "pane.asks") == false && values.int(forKey: "pane.count") == 3)
            values.removeValue(forKey: "pane.message")
            #expect(values.string(forKey: "pane.message") == nil)
        }
    }

    /// 칸이 대지 않은 키는 — 앱의 것이 아니어도 — 없는 것이다.
    @Test
    func aKeyThePanesDidntListIsRefused() {
        withScratchDefaults { defaults, _ in
            defaults.set("theirs", forKey: "other.value")
            let values = UserDefaultsPaneValues(keys: ["pane.message"], defaults: defaults)
            #expect(values.string(forKey: "other.value") == nil)
            values.setString("mine", forKey: "other.value")
            values.removeValue(forKey: "other.value")
            values.setBool(true, forKey: "other.flag")
            #expect(defaults.string(forKey: "other.value") == "theirs")
            #expect(defaults.object(forKey: "other.flag") == nil)
        }
    }

    /// 앱의 키 — 설정 · 모서리 자리 · 배치와 그 키 · 옆에 둔 목록 · macOS 가 읽는 것 — 는 칸이 목록에 적어도 칸에게 없는 것이다.
    @Test
    func theAppsOwnKeysAreRefused() {
        withScratchDefaults { defaults, _ in
            defaults.set(8, forKey: "grid.columns")
            defaults.set("dark", forKey: "appearanceMode")
            defaults.set("{}", forKey: "KeyboardShortcuts_showGridPanel")
            defaults.set("kept", forKey: "cornerPalette.left.unreadable")
            defaults.set("kept", forKey: "layoutShortcuts.unreadable-2")
            let listed = ["grid.columns", "appearanceMode", "KeyboardShortcuts_showGridPanel", "cornerPalette.enabled",
                          "cornerPalette.left.unreadable", "layoutShortcuts.unreadable-2"]
            let values = UserDefaultsPaneValues(keys: listed, defaults: defaults)
            #expect(values.int(forKey: "grid.columns") == nil)
            #expect(values.string(forKey: "appearanceMode") == nil)
            #expect(values.string(forKey: "KeyboardShortcuts_showGridPanel") == nil)
            #expect(values.string(forKey: "cornerPalette.left.unreadable") == nil)
            values.setInt(2, forKey: "grid.columns")
            values.setString("light", forKey: "appearanceMode")
            values.removeValue(forKey: "KeyboardShortcuts_showGridPanel")
            values.setBool(false, forKey: "cornerPalette.enabled")
            values.setString("theirs", forKey: "cornerPalette.left.unreadable")
            values.removeValue(forKey: "layoutShortcuts.unreadable-2")
            #expect(defaults.integer(forKey: "grid.columns") == 8)
            #expect(defaults.string(forKey: "appearanceMode") == "dark")
            #expect(defaults.string(forKey: "KeyboardShortcuts_showGridPanel") == "{}")
            #expect(defaults.object(forKey: "cornerPalette.enabled") == nil)
            #expect(defaults.string(forKey: "cornerPalette.left.unreadable") == "kept")
            #expect(defaults.string(forKey: "layoutShortcuts.unreadable-2") == "kept")
        }
    }
}
