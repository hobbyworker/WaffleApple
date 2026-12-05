//
//  WaffleUITests.swift
//  WaffleUITests
//
//  ⚠️ 이 타겟은 공유 스킴 `Waffle` 의 테스트 액션에 **들어 있지 않다** — 메뉴바 전용
//  (accessory) 앱은 창도 활성화도 없어 `XCUIApplication.launch()` 의 런치 핸드셰이크가
//  끝나지 않고, 매달리다 "Lost connection to testmanagerd" 로 실패한다. Xcode 에서 손으로만.
//

import XCTest

final class WaffleUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()
    }
}
