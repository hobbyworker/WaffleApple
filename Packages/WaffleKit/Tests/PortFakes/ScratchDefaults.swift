import Foundation

/// 테스트마다 따로 쓰는 UserDefaults 도메인 — 진짜 설정을 건드리지 않는다. ⚠️ 이름(`waffle.tests.scratch.1`,
/// `.2` …)은 **돌려 쓴다.** cfprefsd 가 지운 도메인의 plist 를 프로세스가 끝난 뒤 다시 쓰므로, 매번 새로 지으면 쌓인다.
/// 테스트 타깃들이 한 프로세스에서 돌아서 번호를 이 한 곳이 센다.
@MainActor
public func withScratchDefaults<T>(_ body: (UserDefaults, String) throws -> T) rethrows -> T {
    ScratchDomains.used += 1
    let name = "waffle.tests.scratch.\(ScratchDomains.used)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    defer { defaults.removePersistentDomain(forName: name) }
    return try body(defaults, name)
}

/// The same, for a test that waits — on another process, say.
@MainActor
public func withScratchDefaults<T>(_ body: (UserDefaults, String) async throws -> T) async rethrows -> T {
    ScratchDomains.used += 1
    let name = "waffle.tests.scratch.\(ScratchDomains.used)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    defer { defaults.removePersistentDomain(forName: name) }
    return try await body(defaults, name)
}

@MainActor
private enum ScratchDomains {
    static var used = 0
}
