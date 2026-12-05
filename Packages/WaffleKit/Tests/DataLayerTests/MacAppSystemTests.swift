import DataLayer
import Foundation
import PortFakes
import Testing

/// macOS 가 시작할 때 읽는 두 값 — 다음 실행의 언어와 앱의 방향. 앱의 설정 도메인에 놓인다.
@MainActor
struct MacAppSystemTests {
    private func stored(_ key: String, _ defaults: UserDefaults, _ name: String) -> Any? {
        defaults.persistentDomain(forName: name)?[key]
    }

    @Test
    func theNextLaunchsLanguagesAreAppleLanguages() {
        withScratchDefaults { defaults, name in
            let system = MacAppSystem(defaults: defaults)
            system.setPreferredLanguages(["ko"])
            #expect(stored("AppleLanguages", defaults, name) as? [String] == ["ko"])
            system.setPreferredLanguages(nil)
            #expect(stored("AppleLanguages", defaults, name) == nil)
        }
    }

    /// 오른쪽에서 왼쪽은 `AppleTextDirection` 을 켜서, 아니면 그 값을 지워 시스템에 맡긴다.
    @Test
    func rightToLeftIsAppleTextDirection() {
        withScratchDefaults { defaults, name in
            let system = MacAppSystem(defaults: defaults)
            system.setRightToLeftLayout(true)
            #expect(stored("AppleTextDirection", defaults, name) as? Bool == true)
            system.setRightToLeftLayout(false)
            #expect(stored("AppleTextDirection", defaults, name) == nil)
        }
    }
}
