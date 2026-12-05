import Domain
import PortFakes
import Testing

/// 설정 ▸ UI — 모양, 다음 실행의 언어와 그 방향, Dock 아이콘.
@MainActor
struct InterfaceSettingsTests {
    private let store = FakeSettings()
    private let system = FakeSystem()
    private var settings: InterfaceSettings { InterfaceSettings(store: store, system: system) }

    @Test
    func theSystemsAppearanceUntilOneIsChosen() {
        let settings = settings
        #expect(settings.appearance == .system)
        settings.appearance = .dark
        #expect(store.appearanceValue == .dark)
        #expect(settings.appearance == .dark)
    }

    @Test
    func relaunchingIsTheSystems() async {
        #expect(await settings.relaunch() == nil)
        #expect(system.relaunches == 1)
        system.relaunchFailure = RelaunchFailure(domain: "NSCocoaErrorDomain", code: 4)
        #expect(await settings.relaunch() == RelaunchFailure(domain: "NSCocoaErrorDomain", code: 4))
    }

    /// 고른 언어는 고른 것으로 남고, 다음 실행의 언어는 따로 정한다 — 시스템을 따르면 시스템의 순서로.
    @Test
    func theLanguageChoiceIsKeptAndTheNextLaunchFollowsIt() {
        let settings = settings
        #expect(settings.languageChoice == .followSystem)
        settings.languageChoice = .language("ko")
        #expect(store.languageValue == .language("ko"))
        #expect(system.preferredLanguages == nil)   // 고르기만 해서는 아무것도 바뀌지 않는다
        settings.applyLanguageForNextLaunch(.language("ko"))
        #expect(system.preferredLanguages == .some(["ko"]))
        settings.applyLanguageForNextLaunch(.followSystem)
        #expect(system.preferredLanguages == .some(nil))
        #expect(system.relaunches == 0)   // 다시 실행은 사용자가 고른다
    }

    /// 오른쪽에서 왼쪽으로 쓰는 언어면 어느 언어든 앱을 뒤집고, 아니면 시스템에 맡긴다 — 이름이 아니라 방향으로.
    @Test
    func theLayoutDirectionFollowsTheLanguagesDirectionNotItsName() {
        let settings = settings
        for language in ["ar", "he", "fa", "ur"] {
            settings.matchLayoutDirection(toLanguage: language)
            #expect(system.rightToLeft == true, "\(language)")
        }
        for language in ["en", "ko", "ja", nil] as [String?] {
            settings.matchLayoutDirection(toLanguage: "ar")
            settings.matchLayoutDirection(toLanguage: language)
            #expect(system.rightToLeft == false, "\(language ?? "nil")")
        }
    }

    /// Dock 선택은 남겨 두는 것과 지금 보이는 것이 따로다 — 시작할 때는 남겨 둔 것을 적용한다.
    @Test
    func theDockChoiceIsKeptAndAppliedApart() {
        let settings = settings
        #expect(!settings.showsDockIcon)
        settings.showsDockIcon = true
        #expect(store.bools[.showsDockIcon] == true)
        #expect(system.dockIcon == nil)
        settings.showDockIcon(true)
        #expect(system.dockIcon == true)
        store.set(false, for: .showsDockIcon)
        settings.applyStoredDockIcon()
        #expect(system.dockIcon == false)
    }
}
