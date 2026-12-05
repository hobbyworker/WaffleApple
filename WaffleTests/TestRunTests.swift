//
//  TestRunTests.swift
//  WaffleTests
//
//  The app these tests run in writes nothing of the user's: it keeps to the tests' own defaults and folder.
//

import Foundation
import Testing
@testable import Waffle

/// 시험이 띄운 앱은 사용자의 설정 · 파일 · 로그인 항목에 쓰지 않고 앱의 설정을 읽지 않는다 — XCTest 가 호스트에 주는
/// 표시로 그 실행을 알아본다. XCTest 가 그 표시를 그만두면 여기서 실패한다.
struct TestRunTests {
    @Test
    func theAppTheTestsStartedKeepsToTheTestsOwnName() {
        #expect(CompositionRoot.testRunName(environment: ProcessInfo.processInfo.environment, appIdentifier: "x")
                == "x.tests")
        #expect(CompositionRoot.testRunName(environment: [:], appIdentifier: "x") == nil)
    }

    /// 시험이 띄운 앱은 그 언어의 방향을 이 프로세스의 인자에만 둔다 — 앱의 설정 도메인에는 쓰지 않는다. 루트가 시험의
    /// 실행에 시험의 구현(`TestRunAppSystem`)을 세웠는지를 본다. 다른 언어로는 `xcodebuild test -testLanguage <code>`.
    @Test
    func theAppTheTestsStartedLaysItselfOutInItsArgumentsAlone() {
        let language = Bundle.main.preferredLocalizations.first ?? "en"
        let rightToLeft = Locale.Language(identifier: language).characterDirection == .rightToLeft
        let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        #expect(arguments["AppleTextDirection"] as? Bool == rightToLeft, "\(language)")
    }
}
