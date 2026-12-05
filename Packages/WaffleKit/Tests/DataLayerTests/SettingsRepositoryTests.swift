import DataLayer
import Domain
import Foundation
import PortFakes
import Testing

/// 설정이 놓이는 이름과 그 값을 읽는 법 — 이름은 앞선 판들이 쓴 그대로이고, 다른 종류로 놓인 값은 없는 것으로
/// 읽는다(그러면 Domain 이 기본값을 쓴다). 바뀌면 곧바로 알린다.
@MainActor
struct SettingsRepositoryTests {
    /// 앞선 판들이 쓴 이름. 하나라도 바뀌면 사용자가 둔 값이 사라진다.
    private static let names: [(Setting, String)] = [
        (.columns, "grid.columns"), (.rows, "grid.rows"), (.startsWithDefaultGrid, "grid.startsWithDefault"),
        (.lastColumns, "grid.lastColumns"), (.lastRows, "grid.lastRows"),
        (.edgeMarginsEnabled, "margins.edgesEnabled"), (.marginTop, "margins.top"), (.marginLeft, "margins.left"),
        (.marginBottom, "margins.bottom"), (.marginRight, "margins.right"), (.gapsEnabled, "margins.gapsEnabled"),
        (.gapHorizontal, "margins.gapHorizontal"), (.gapVertical, "margins.gapVertical"),
        (.keepsPanelOpen, "panel.keepsOpen"), (.showsResizePreview, "panel.showsPreview"),
        (.backgroundOpacity, "panel.opacity"), (.gridOpacity, "panel.gridOpacity"),
        (.showsGridControls, "panel.showsGridControls"), (.cyclesScreens, "shortcuts.cyclesScreens"),
        (.lastLayoutColumns, "shortcuts.lastColumns"), (.lastLayoutRows, "shortcuts.lastRows"),
        (.cornerPaletteEnabled, "cornerPalette.enabled"), (.showsDockIcon, "showsDockIcon"),
        (.developerMode, "developerModeEnabled"),
    ]

    @Test
    func everySettingIsKeptUnderTheNameEarlierVersionsUsed() {
        #expect(Self.names.count == Setting.allCases.count)
        withScratchDefaults { defaults, name in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            for (setting, key) in Self.names {
                repository.set(7, for: setting)
                #expect(defaults.persistentDomain(forName: name)?[key] as? Int == 7, "\(key)")
            }
            repository.setAppearance(.dark)
            repository.setLanguageChoice(.language("ko"))
            let domain = defaults.persistentDomain(forName: name) ?? [:]
            #expect(domain["appearanceMode"] as? String == "dark")
            #expect(domain["uiLanguageOverride"] as? String == "ko")
        }
    }

    /// 쓴 종류 그대로 남는다 — Bool 은 CFBoolean, 수는 정수와 실수.
    @Test
    func eachValueIsWrittenAsItsKind() throws {
        try withScratchDefaults { defaults, name in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            repository.set(false, for: .keepsPanelOpen)
            repository.set(12, for: .columns)
            repository.set(0.5, for: .gridOpacity)
            let domain = try #require(defaults.persistentDomain(forName: name))
            let bool = try #require(domain["panel.keepsOpen"] as? NSNumber)
            #expect(CFGetTypeID(bool) == CFBooleanGetTypeID())
            let int = try #require(domain["grid.columns"] as? NSNumber)
            #expect(!CFNumberIsFloatType(int) && int.intValue == 12)
            let double = try #require(domain["panel.gridOpacity"] as? NSNumber)
            #expect(CFNumberIsFloatType(double) && double.doubleValue == 0.5)
        }
    }

    /// 손으로 고친 값은 Windows 판과 같이 읽는다 — 정수 자리의 소수는 가까운 정수로(반은 짝수로), 켬끔 자리의 1 · 0 은
    /// 켬 · 끔. 그 밖의 다른 종류(글자, 켬끔 자리의 2, 숫자 자리의 켬끔)와 32비트 정수의 범위를 넘는 수는 없는 것이다.
    @Test
    func aValueChangedByHandIsReadAsTheOtherEditionReadsIt() {
        withScratchDefaults { defaults, _ in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            defaults.set(7.5, forKey: "grid.columns")
            defaults.set(8.5, forKey: "grid.rows")
            defaults.set(1, forKey: "panel.keepsOpen")
            defaults.set(0, forKey: "panel.showsPreview")
            defaults.set(2, forKey: "margins.gapsEnabled")
            defaults.set(true, forKey: "margins.top")
            defaults.set("8", forKey: "margins.left")
            defaults.set("0.5", forKey: "panel.gridOpacity")
            defaults.set(1, forKey: "panel.opacity")
            defaults.set(3_000_000_000, forKey: "margins.right")
            defaults.set(2_147_483_647.4, forKey: "grid.lastColumns")
            #expect(repository.int(.columns) == 8)
            #expect(repository.int(.rows) == 8)
            #expect(repository.int(.marginRight) == nil)
            #expect(repository.int(.lastColumns) == 2_147_483_647)
            #expect(repository.bool(.keepsPanelOpen) == true)
            #expect(repository.bool(.showsResizePreview) == false)
            #expect(repository.bool(.gapsEnabled) == nil)
            #expect(repository.int(.marginTop) == nil)
            #expect(repository.int(.marginLeft) == nil)
            #expect(repository.double(.gridOpacity) == nil)
            #expect(repository.double(.backgroundOpacity) == 1)   // 정수 1 은 실수 1 이기도 하다
            #expect(repository.int(.marginBottom) == nil)           // 두지 않은 값
        }
    }

    /// 모양과 언어는 글자로 놓인다. 시스템을 따르는 것도 고른 것으로 남는다 — 고른 적 없는 것과 다르다.
    @Test
    func appearanceAndLanguageAreKeptAsWords() {
        withScratchDefaults { defaults, _ in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            #expect(repository.appearance() == nil && repository.languageChoice() == nil)
            for (appearance, word) in [(Appearance.system, "system"), (.light, "light"), (.dark, "dark")] {
                repository.setAppearance(appearance)
                #expect(defaults.string(forKey: "appearanceMode") == word)
                #expect(repository.appearance() == appearance)
            }
            defaults.set("blue", forKey: "appearanceMode")
            #expect(repository.appearance() == nil)

            repository.setLanguageChoice(.followSystem)
            #expect(defaults.string(forKey: "uiLanguageOverride") == "system")
            #expect(repository.languageChoice() == .followSystem)
            defaults.set("pt-PT", forKey: "uiLanguageOverride")
            #expect(repository.languageChoice() == .language("pt-PT"))
        }
    }

    /// 이 프로세스에서 쓴 값은 그 자리에서 알린다. 그만두면 더 알리지 않는다.
    @Test
    func aWriteInThisProcessIsHeardAtOnceUntilTheWatchIsCancelled() {
        withScratchDefaults { defaults, _ in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            var heard = 0
            let watch = repository.watchChanges { heard += 1 }
            repository.set(3, for: .columns)
            #expect(heard >= 1)
            let before = heard
            defaults.set(true, forKey: "margins.gapsEnabled")   // 다른 길로 쓴 것도
            #expect(heard > before)
            watch.cancel()
            let after = heard
            repository.set(4, for: .columns)
            #expect(heard == after)
        }
    }

    /// 다른 프로세스가 쓴 값(`defaults write`)은 점 없는 이름만 들린다 — 설정 창이 전부터 그렇게 따라왔다.
    @Test
    func aWriteFromAnotherProcessIsHeardForANameWithoutADot() async throws {
        try await withScratchDefaults { defaults, name in
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            var heard = 0
            let watch = repository.watchChanges { heard += 1 }
            defer { watch.cancel() }
            let writer = Process()
            writer.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
            writer.arguments = ["write", name, "showsDockIcon", "-bool", "true"]
            try writer.run()
            writer.waitUntilExit()
            for _ in 0..<100 where heard == 0 {
                try await Task.sleep(for: .milliseconds(50))
            }
            #expect(heard > 0)
            #expect(repository.bool(.showsDockIcon) == true)
        }
    }
}
