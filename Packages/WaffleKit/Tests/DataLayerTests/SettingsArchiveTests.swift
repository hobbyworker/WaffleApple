import DataLayer
import Domain
import Foundation
import PortFakes
import Testing

/// 설정 내보내기 · 가져오기 · 모든 설정 초기화 — 무엇이 파일에 들어가고, 가져올 때 무엇이 바뀌며, 초기화가
/// 무엇을 지우는지. 키는 앞선 판들이 쓴 이름 그대로 적는다 — 그 이름이 약속이다. 진짜 설정을 건드리지 않도록
/// `withScratchDefaults` 에서.
@MainActor
struct SettingsArchiveTests {
    private func withScratch(extra: [String] = [], extraBools: [String] = [],
                             _ body: (UserDefaultsSettingsArchive, UserDefaults, String) throws -> Void) rethrows {
        try withScratchDefaults { defaults, name in
            try body(UserDefaultsSettingsArchive(defaults: defaults, domain: name, extraStringKeys: extra,
                                                 extraBoolKeys: extraBools), defaults, name)
        }
    }

    /// 그 도메인에 저장된 값만. `object(forKey:)` 는 전역 도메인까지 뒤져서 `AppleLanguages`
    /// 같은 키는 늘 무언가를 돌려준다.
    private func stored(_ key: String, in defaults: UserDefaults, _ name: String) -> Any? {
        defaults.persistentDomain(forName: name)?[key]
    }

    private func plist(_ dict: [String: Any]) throws -> Data {
        try PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0)
    }

    private func read(_ data: Data) throws -> [String: Any] {
        try #require(try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    }

    private static let mark = UserDefaultsSettingsArchive.formatKey
    private static let all = SettingsPart.allCases

    /// 설정 파일은 XML 속성 목록이고, 그 꼴의 이름(확장자)도 여기서 건너간다.
    @Test
    func theFileIsAPropertyListAndSaysSo() throws {
        try withScratch { archive, _, _ in
            #expect(archive.fileExtension == "plist")
            let data = try #require(archive.exportData(Self.all))
            #expect(String(decoding: data.prefix(5), as: UTF8.self) == "<?xml")
            #expect(try PropertyListSerialization.propertyList(from: data, format: nil) is [String: Any])
        }
    }

    /// 파일에는 옮길 수 있는 설정과 앱 표시만 — 탭 · 창 위치 · 남의 기록 · 임시 칸 · 옆에 둔 목록은 빠진다. 옆에 둔 목록은
    /// 밖에서 온 칸이 그 이름을 대도 빠진다. 수는 그 종류 그대로다.
    @Test
    func exportCarriesOnlyPortableSettings() throws {
        try withScratch(extra: ["layoutShortcuts.unreadable"]) { archive, defaults, _ in
            defaults.set(8, forKey: "grid.columns")
            defaults.set(0.6, forKey: "panel.opacity")
            defaults.set(Data("[]".utf8), forKey: "layoutShortcuts")
            defaults.set("{\"carbonKeyCode\":2}", forKey: "KeyboardShortcuts_showGridPanel")
            defaults.set("{\"carbonKeyCode\":3}", forKey: "KeyboardShortcuts_layoutDraft")
            defaults.set("grid", forKey: "preferenceTab")
            defaults.set("{{0, 0}, {700, 520}}", forKey: "NSWindow Frame Settings")
            defaults.set(Date(), forKey: "someone.lastCheckTime")
            defaults.set("kept", forKey: "layoutShortcuts.unreadable")
            defaults.set(Data("kept".utf8), forKey: "cornerPalette.left.unreadable")

            let file = try read(#require(archive.exportData(Self.all)))
            #expect(Set(file.keys) == ["grid.columns", "panel.opacity", "layoutShortcuts",
                                       "KeyboardShortcuts_showGridPanel", Self.mark])
            #expect(file[Self.mark] as? Int == UserDefaultsSettingsArchive.formatVersion)
            let columns = try #require(file["grid.columns"] as? NSNumber)
            #expect(!CFNumberIsFloatType(columns) && columns.intValue == 8)
            let opacity = try #require(file["panel.opacity"] as? NSNumber)
            #expect(CFNumberIsFloatType(opacity) && opacity.doubleValue == 0.6)
        }
    }

    /// 내보낸 파일의 바이트는 고치기 전에 담은 기준값 그대로다 — 키의 이름 · 값의 종류 · 차례 · 앱 표시까지.
    @Test
    func theExportedBytesAreTheBaseline() throws {
        try withScratch(extra: ["extra.note"], extraBools: ["extra.flag"]) { archive, defaults, _ in
            defaults.set(8, forKey: "grid.columns")
            defaults.set(0.6, forKey: "panel.opacity")
            defaults.set(false, forKey: "cornerPalette.enabled")
            defaults.set(Data("[]".utf8), forKey: "layoutShortcuts")
            defaults.set("dark", forKey: "appearanceMode")
            defaults.set(["ko"], forKey: "AppleLanguages")
            defaults.set(false, forKey: "extra.flag")
            defaults.set("{\"carbonKeyCode\":2}", forKey: "KeyboardShortcuts_showGridPanel")
            defaults.set("{\"carbonKeyCode\":3}", forKey: "KeyboardShortcuts_layoutDraft")
            defaults.set("hi", forKey: "extra.note")
            defaults.set("grid", forKey: "preferenceTab")
            let text = String(decoding: try #require(archive.exportData(Self.all)), as: UTF8.self)
            #expect(text == Self.baseline)
        }
    }

    private static let baseline = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
        \t<key>AppleLanguages</key>
        \t<array>
        \t\t<string>ko</string>
        \t</array>
        \t<key>KeyboardShortcuts_showGridPanel</key>
        \t<string>{"carbonKeyCode":2}</string>
        \t<key>WaffleSettingsFormat</key>
        \t<integer>1</integer>
        \t<key>appearanceMode</key>
        \t<string>dark</string>
        \t<key>cornerPalette.enabled</key>
        \t<false/>
        \t<key>extra.flag</key>
        \t<false/>
        \t<key>extra.note</key>
        \t<string>hi</string>
        \t<key>grid.columns</key>
        \t<integer>8</integer>
        \t<key>layoutShortcuts</key>
        \t<data>
        \tW10=
        \t</data>
        \t<key>panel.opacity</key>
        \t<real>0.59999999999999998</real>
        </dict>
        </plist>
        
        """

    /// 옮길 수 있는 것은 하나도 빠지지 않는다 — 모든 설정(개발자 모드까지), 모서리의 일곱 자리, 배치, 언어, 단축키.
    @Test
    func everyPortableSettingTravels() throws {
        let portable = [
            "grid.columns", "grid.rows", "grid.startsWithDefault", "grid.lastColumns", "grid.lastRows",
            "margins.edgesEnabled", "margins.top", "margins.left", "margins.bottom", "margins.right",
            "margins.gapsEnabled", "margins.gapHorizontal", "margins.gapVertical",
            "panel.keepsOpen", "panel.showsPreview", "panel.opacity", "panel.gridOpacity", "panel.showsGridControls",
            "shortcuts.cyclesScreens", "shortcuts.lastColumns", "shortcuts.lastRows",
            "cornerPalette.enabled", "showsDockIcon", "developerModeEnabled",
        ]
        let blobs = ["layoutShortcuts", "cornerPalette.topLeft", "cornerPalette.top", "cornerPalette.topRight",
                     "cornerPalette.left", "cornerPalette.right", "cornerPalette.bottomLeft",
                     "cornerPalette.bottomRight"]
        try withScratch { archive, defaults, _ in
            for key in portable { defaults.set(1, forKey: key) }
            for key in blobs { defaults.set(Data("[]".utf8), forKey: key) }
            defaults.set("dark", forKey: "appearanceMode")
            defaults.set("ko", forKey: "uiLanguageOverride")
            defaults.set(["ko"], forKey: "AppleLanguages")
            defaults.set("{}", forKey: "KeyboardShortcuts_layout-0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9")
            let file = try read(#require(archive.exportData(Self.all)))
            #expect(Set(file.keys) == Set(portable + blobs + [
                "appearanceMode", "uiLanguageOverride", "AppleLanguages",
                "KeyboardShortcuts_layout-0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9", Self.mark]))
        }
    }

    /// 아무것도 바꾸지 않았어도 표시만 든 파일이 나오고, 그것을 가져오면 모두 기본값으로 돌아간다.
    @Test
    func anUntouchedAppStillExportsAndThatFileMeansDefaults() throws {
        try withScratch { fresh, _, _ in
            let file = try #require(fresh.exportData(Self.all))
            #expect(Set(try read(file).keys) == [Self.mark])

            try withScratch { archive, defaults, name in
                defaults.set(3, forKey: "grid.rows")
                try archive.importData(file, taking: Self.all, clearing: Self.all)
                #expect(stored("grid.rows", in: defaults, name) == nil)
            }
        }
    }

    /// 가져오기는 옮길 수 있는 설정을 파일의 것으로 **바꾼다** — 파일에 없는 값은 기본값으로
    /// 돌아가고, 형이 틀린 값과 모르는 키는 들어오지 않으며, 옮길 수 없는 것은 그대로다. 켬끔 자리의
    /// 1 · 0 은 읽는 쪽과 같이 받는다(Windows 판과 같다).
    @Test
    func importReplacesThePortableSettings() throws {
        try withScratch { archive, defaults, name in
            defaults.set(3, forKey: "grid.columns")
            defaults.set(20, forKey: "margins.top")
            defaults.set("grid", forKey: "preferenceTab")

            try archive.importData(plist([
                Self.mark: 1,
                "grid.columns": 10,
                "panel.opacity": 0.5,
                "grid.rows": "four",                       // 형이 틀렸다
                "panel.keepsOpen": 1,                      // 켬으로 읽는다
                "margins.gapsEnabled": 2,                  // 켬도 끔도 아니다
                "margins.left": true,                      // 숫자 자리의 켬끔
                "appearanceMode": 7,                       // 형이 틀렸다
                "AppleLanguages": ["ko", 3],               // 형이 섞였다
                "KeyboardShortcuts_showGridPanel": false,  // 꺼 둔 단축키
                "KeyboardShortcuts_layoutDraft": "{}",     // 임시 칸
                "somebodyElses.key": true,
            ]), taking: Self.all, clearing: Self.all)

            #expect(defaults.integer(forKey: "grid.columns") == 10)
            #expect(defaults.double(forKey: "panel.opacity") == 0.5)
            #expect(stored("margins.top", in: defaults, name) == nil)
            #expect(stored("grid.rows", in: defaults, name) == nil)
            #expect(stored("panel.keepsOpen", in: defaults, name) as? Int == 1)
            #expect(stored("margins.gapsEnabled", in: defaults, name) == nil)
            #expect(stored("margins.left", in: defaults, name) == nil)
            #expect(stored("appearanceMode", in: defaults, name) == nil)
            #expect(stored("AppleLanguages", in: defaults, name) == nil)
            #expect(stored("KeyboardShortcuts_showGridPanel", in: defaults, name) as? Bool == false)
            #expect(stored("KeyboardShortcuts_layoutDraft", in: defaults, name) == nil)
            #expect(stored("somebodyElses.key", in: defaults, name) == nil)
            #expect(defaults.string(forKey: "preferenceTab") == "grid")
        }
    }

    /// 부분은 부르는 쪽이 고른다 — 고른 부분의 키만 나가고 들어오며, 지우라고 한 부분만 지운다.
    @Test
    func onlyThePartsAskedForGoOutAndComeIn() throws {
        try withScratch(extra: ["extra.note"], extraBools: ["extra.flag"]) { archive, defaults, name in
            defaults.set(8, forKey: "grid.columns")
            defaults.set(Data("[]".utf8), forKey: "layoutShortcuts")
            defaults.set("hi", forKey: "extra.note")
            defaults.set(false, forKey: "extra.flag")
            defaults.set("{}", forKey: "KeyboardShortcuts_showGridPanel")
            let settingsOnly = try read(#require(archive.exportData([.settings])))
            #expect(Set(settingsOnly.keys) == ["grid.columns", Self.mark])
            let outside = try read(#require(archive.exportData([.outside, .shortcutKeys])))
            #expect(Set(outside.keys) == ["extra.note", "extra.flag", "KeyboardShortcuts_showGridPanel", Self.mark])

            // 설정만 받아들이고 아무것도 지우지 않으면: 파일의 설정이 들어오고, 나머지는 그대로다.
            try archive.importData(plist([Self.mark: 1, "grid.rows": 4, "layoutShortcuts": Data("[1]".utf8)]),
                                   taking: [.settings], clearing: [])
            #expect(defaults.integer(forKey: "grid.columns") == 8)
            #expect(defaults.integer(forKey: "grid.rows") == 4)
            #expect(defaults.data(forKey: "layoutShortcuts") == Data("[]".utf8))
            // 배치만 지우면: 배치만 빈다.
            try archive.importData(plist([Self.mark: 1]), taking: [], clearing: [.layouts])
            #expect(stored("layoutShortcuts", in: defaults, name) == nil)
            #expect(defaults.integer(forKey: "grid.columns") == 8)
            #expect(defaults.string(forKey: "extra.note") == "hi")
        }
    }

    /// 앱 표시가 없는 파일은 아무것도 바꾸지 않는다 — 다른 앱의 설정 파일과 키가 겹칠 수 있다.
    @Test
    func aFileWithoutTheMarkChangesNothing() throws {
        try withScratch { archive, defaults, name in
            defaults.set(8, forKey: "grid.columns")
            let sibling = try plist(["showsDockIcon": false, "appearanceMode": "dark"])
            #expect(throws: SettingsImportError.notASettingsFile) { try archive.importData(sibling, taking: Self.all, clearing: Self.all) }
            #expect(throws: SettingsImportError.notASettingsFile) {
                try archive.importData(Data("not a plist".utf8), taking: Self.all, clearing: Self.all)
            }
            #expect(defaults.integer(forKey: "grid.columns") == 8)
            #expect(stored("appearanceMode", in: defaults, name) == nil)
        }
    }

    /// 더 새 판이 쓴 파일은 이 판이 잘못 읽을 수 있으니 받지 않는다.
    @Test
    func aNewerFormatIsRefused() throws {
        try withScratch { archive, defaults, _ in
            defaults.set(8, forKey: "grid.columns")
            let newer = try plist([Self.mark: UserDefaultsSettingsArchive.formatVersion + 1, "grid.columns": 2])
            #expect(throws: SettingsImportError.newerFormat) { try archive.importData(newer, taking: Self.all, clearing: Self.all) }
            #expect(defaults.integer(forKey: "grid.columns") == 8)
        }
    }

    /// 다른 Mac 에서 가져온 뒤 내보내면 같은 파일이다 — 그쪽에만 있던 값은 남지 않는다.
    @Test
    func settingsCarryAcrossToAnotherMac() throws {
        try withScratch { mine, defaults, _ in
            defaults.set(12, forKey: "grid.columns")
            defaults.set(true, forKey: "margins.gapsEnabled")
            defaults.set(["ko"], forKey: "AppleLanguages")
            defaults.set(Data("[1]".utf8), forKey: "layoutShortcuts")
            let file = try #require(mine.exportData(Self.all))

            try withScratch { theirs, other, _ in
                other.set(2, forKey: "grid.rows")
                try theirs.importData(file, taking: Self.all, clearing: Self.all)
                #expect(NSDictionary(dictionary: try read(#require(theirs.exportData(Self.all)))) == NSDictionary(dictionary: try read(file)))
            }
        }
    }

    /// 새 배치가 시작하는 격자(마지막으로 저장한 배치의 것)도 배치 목록과 함께 옮겨 간다.
    @Test
    func theLastLayoutGridTravelsWithTheLayouts() throws {
        try withScratch { mine, defaults, _ in
            defaults.set(7, forKey: "shortcuts.lastColumns")
            defaults.set(5, forKey: "shortcuts.lastRows")
            let file = try #require(mine.exportData(Self.all))
            #expect(Set(try read(file).keys) == ["shortcuts.lastColumns", "shortcuts.lastRows", Self.mark])

            try withScratch { theirs, other, _ in
                try theirs.importData(file, taking: Self.all, clearing: Self.all)
                #expect(other.integer(forKey: "shortcuts.lastColumns") == 7)
                #expect(other.integer(forKey: "shortcuts.lastRows") == 5)
            }
        }
    }

    /// 저장소 밖의 설정 면과 기능이 알려 준 키 — 문자열과 스위치 — 도 함께 옮겨 가고, 알려 주지 않은 것은 남는다.
    @Test
    func theOutsideValuesTravelToo() throws {
        try withScratch(extra: ["extra.note"], extraBools: ["extra.flag"]) { archive, defaults, _ in
            defaults.set("hello", forKey: "extra.note")
            defaults.set(true, forKey: "extra.flag")
            let file = try read(#require(archive.exportData(Self.all)))
            #expect(file["extra.note"] as? String == "hello")
            #expect(file["extra.flag"] as? Bool == true)

            try archive.importData(plist([Self.mark: 1, "extra.flag": "yes"]), taking: Self.all, clearing: Self.all)
            #expect(defaults.object(forKey: "extra.flag") == nil)   // 형이 틀렸다
        }
        try withScratch { archive, defaults, _ in
            defaults.set("hello", forKey: "extra.note")
            defaults.set(true, forKey: "extra.flag")
            let file = try read(#require(archive.exportData(Self.all)))
            #expect(file["extra.note"] == nil)
            #expect(file["extra.flag"] == nil)
        }
    }

    /// "모든 설정 초기화"는 목록에 없는 키까지 — 앱이 두지 않는 종류까지 — 도메인을 통째로 비운다.
    @Test
    func resetWipesTheWholeDomain() {
        withScratch { archive, defaults, name in
            defaults.set(8, forKey: "grid.columns")
            defaults.set("grid", forKey: "preferenceTab")
            defaults.set(Date(), forKey: "someone.lastCheckTime")
            defaults.set("anything", forKey: "a key nobody listed")
            archive.removeAll()
            #expect((defaults.persistentDomain(forName: name) ?? [:]).isEmpty)
        }
    }

    /// 다른 도메인의 값(시스템 전체의 `AppleLanguages` 같은)은 이 앱의 것이 아니다 — 파일에 들지 않는다.
    @Test
    func onlyTheAppsOwnDomainIsExported() throws {
        try withScratch { archive, defaults, _ in
            #expect(defaults.object(forKey: "AppleLanguages") != nil)   // 전역 도메인에서 온다
            let file = try read(#require(archive.exportData(Self.all)))
            #expect(Set(file.keys) == [Self.mark])
        }
    }
}
