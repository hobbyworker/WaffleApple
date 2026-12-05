import Foundation
import Testing
import Presentation

/// 앱이 스스로에 대해 말하는 것 — 사이트의 면은 앱이 도는 언어로, 사이트가 없는 빌드에는 없다. 번들이 주지 않은 것은
/// 대신하는 값으로.
struct AppInfoTests {
    @Test
    func thePagesAreTheSitesInTheAppsLanguage() {
        let info = AppInfo(names: ["Waffle"], version: "1.0", build: "7", copyright: "", site: "https://example.com",
                           language: "ko")
        #expect(info.homePage?.absoluteString == "https://example.com/ko/")
        #expect(info.supportPage?.absoluteString == "https://example.com/ko/support/")
        #expect(info.privacyPolicy?.absoluteString == "https://example.com/ko/privacy/")
    }

    @Test
    func aBuildWithoutASiteHasNoPages() {
        let info = AppInfo(names: ["Waffle"], version: "1.0", build: "7", copyright: "", site: "", language: "ko")
        #expect(info.homePage == nil && info.sharedHomePage == nil && info.supportPage == nil && info.privacyPolicy == nil)
    }

    /// 공유하는 첫 면 — 영어의 뿌리는 끝의 `/` 없이 도메인만, 언어의 면(`/ko/`)은 그대로.
    @Test
    func theSharedHomePageIsTheBareDomainAtTheEnglishRoot() {
        let english = AppInfo(names: ["Waffle"], version: "1.0", build: "7", copyright: "",
                              site: "https://example.com", language: "en")
        #expect(english.homePage?.absoluteString == "https://example.com/")
        #expect(english.sharedHomePage?.absoluteString == "https://example.com")
        let korean = AppInfo(names: ["Waffle"], version: "1.0", build: "7", copyright: "",
                             site: "https://example.com", language: "ko")
        #expect(korean.sharedHomePage?.absoluteString == "https://example.com/ko/")
    }

    /// 이름은 주어진 차례에서 처음 있는 것 — 판과 빌드가 없으면 줄표.
    @Test
    func whatTheBundleLeavesOutHasAStandIn() {
        let info = AppInfo(names: [nil, "Waffle", "waffle-process"], version: nil, build: nil, copyright: "",
                           site: "", language: nil)
        #expect(info.name == "Waffle")
        #expect(info.version == "—" && info.build == "—")
        #expect(AppInfo(names: ["Gaufre", "Waffle"], version: "1.0", build: "7", copyright: "", site: "",
                        language: nil).name == "Gaufre")
    }
}
