//
//  CommandQ.swift
//  Waffle — Views
//
//  ⌘Q 로 앞의 창을 닫는다. 앱은 종료하지 않는다 — 메뉴바 앱이라 앱이 꺼지면
//  상태바 항목과 전역 단축키가 함께 사라진다. 종료는 메뉴의 **종료**다.
//

import AppKit
import Presentation

/// ⌘Q 를 메뉴보다 먼저 가로챈다. 로컬 이벤트 모니터라 이 앱의 키 입력만 보고,
/// 별도 권한이 필요 없다. 메뉴 항목에 단축키를 달면 ⌘Q 가 화면에 표시되므로
/// 메뉴는 표준 그대로 두고 단축키만 여기서 처리한다.
@MainActor
enum CommandQShortcut {
    /// `applicationDidFinishLaunching` 에서 한 번 부른다.
    static func install() {
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // 창이 실제로 닫혔을 때만 이벤트를 삼킨다.
            guard matches(event), WindowCommands.closeFront() else { return event }
            return nil
        }
    }

    /// 이 키 입력이 ⌘Q 인가 — 판단은 `CommandQChord`(Presentation)가 하고, 여기서는 이벤트를
    /// 그 값으로 옮기기만 한다. 조합키는 넷만 넘긴다 — capsLock · fn 은 조합키가 아니다.
    nonisolated static func matches(_ event: NSEvent) -> Bool {
        guard event.type == .keyDown else { return false }
        let flags = event.modifierFlags
        var modifiers: CommandQChord.Modifiers = []
        if flags.contains(.command) { modifiers.insert(.command) }
        if flags.contains(.shift) { modifiers.insert(.shift) }
        if flags.contains(.option) { modifiers.insert(.option) }
        if flags.contains(.control) { modifiers.insert(.control) }
        return CommandQChord.matches(modifiers: modifiers, typed: event.charactersIgnoringModifiers ?? "",
                                     keyCode: event.keyCode)
    }
}

/// SwiftUI 로는 닿지 않는 창 동작.
@MainActor
enum WindowCommands {
    /// 앞의 창을 닫고, 닫으라고 했는지 돌려준다.
    @discardableResult
    static func closeFront() -> Bool {
        close(NSApp.keyWindow ?? NSApp.mainWindow)
    }

    /// 닫힘 가능한 창만 닫는다. 격자 패널 같은 테두리 없는 패널과 시트·얼럿은
    /// 키 윈도우이면서 닫기 단추가 없어서, 그대로 부르면 경고음만 난다.
    @discardableResult
    static func close(_ window: NSWindow?) -> Bool {
        guard let window, window.styleMask.contains(.closable) else { return false }
        // `close()` 가 아니라 `performClose` — 빨간 단추와 같은 길로 가서
        // `windowShouldClose` 를 거친다.
        window.performClose(nil)
        return true
    }
}
