import AppKit
import Presentation
import Testing
@testable import Waffle

/// ⌘Q 는 앱을 끝내지 않고 앞의 창을 닫으며, 어느 메뉴에도 나타나지 않는다.
/// 메뉴 검사는 **살아 있는** `NSApp.mainMenu` 를 본다 — `sendEvent` 는 메뉴 막대가 보이지
/// 않아도 그 메뉴에 `performKeyEquivalent` 를 묻고, 그것이 ⌘Q 로 앱이 끝나던 길이다.
@MainActor
struct CommandQTests {
    /// SwiftUI 가 메뉴를 채우는 런루프 회차는 계약이 아니다 — 경합하지 말고 기다린다.
    private func mainMenu() async throws -> NSMenu {
        for _ in 0..<50 {
            if let menu = NSApp.mainMenu, !menu.items.isEmpty { return menu }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw MainMenuUnavailable()
    }

    private struct MainMenuUnavailable: Error {}

    private func allItems(of menu: NSMenu) -> [NSMenuItem] {
        menu.items.flatMap { item in
            [item] + (item.submenu.map(allItems(of:)) ?? [])
        }
    }

    private func localized(_ value: String.LocalizationValue) -> String {
        String(localized: value, bundle: .main)
    }

    /// The name the menus use — the bundle's, in the language the app runs in.
    private var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? ProcessInfo.processInfo.processName
    }

    /// ⌘Q 는 어디에도 표시되지 않는다 — 창 닫기는 ⌘W 이고, ⌘Q 는 메뉴 밖에서 잡는다.
    @Test
    func noMenuDisplaysCommandQ() async throws {
        let menu = try await mainMenu()
        let items = allItems(of: menu)
        // 빈 메뉴가 엉뚱한 이유로 통과하는 것을 막는다.
        #expect(items.count > 1)

        let commandQ = items.filter {
            $0.keyEquivalent.lowercased() == "q"
                && $0.keyEquivalentModifierMask == .command
        }
        #expect(
            commandQ.isEmpty,
            "⌘Q should appear on no menu item, but is on: \(commandQ.map(\.title))"
        )
    }

    /// 조합키는 넷(⌘⇧⌥⌃)만 따진다 — 넓게 보면 ⌃⌘Q 까지 삼키고, 통째로 보면 capsLock 에
    /// 걸린다. 문자가 먼저이고 물리 키는 **문자가 ASCII 가 아닐 때만** 폴백이다.
    @Test
    func matchesOnlyPlainCommandQ() throws {
        // 매처와 같은 상수. 리터럴을 따로 두면 한쪽만 바뀌어도 테스트는 통과해 버린다.
        let qKey = CommandQChord.qKeyCode
        let wKey: UInt16 = 0x0D            // kVK_ANSI_W — 매처가 모르는 값
        let quoteKey: UInt16 = 0x27        // kVK_ANSI_Quote — Dvorak 에서 q 가 앉는 자리
        let cases: [(String, NSEvent.ModifierFlags, String, UInt16, Bool)] = [
            ("⌘Q", .command, "q", qKey, true),
            ("⌘Q (대문자)", .command, "Q", qKey, true),
            ("⌘Q (한글 입력기 — 문자가 ㅂ 로 온다)", .command, "ㅂ", qKey, true),
            ("⌘Q (러시아어 배열 — 문자가 й 로 온다)", .command, "й", qKey, true),
            ("⇪⌘Q (capsLock 은 조합키가 아니다)", [.command, .capsLock], "q", qKey, true),
            ("Dvorak — q 가 앉은 자리(문자가 q)", .command, "q", quoteKey, true),
            ("Dvorak — ANSI Q 자리지만 문자는 '", .command, "'", qKey, false),
            ("⇧⌘Q", [.command, .shift], "q", qKey, false),
            ("⌥⌘Q", [.command, .option], "q", qKey, false),
            ("⌃⌘Q", [.command, .control], "q", qKey, false),
            ("⌘W", .command, "w", wKey, false),
            ("맨 q", [], "q", qKey, false),
        ]
        for (name, modifiers, characters, keyCode, expected) in cases {
            let event = try #require(
                NSEvent.keyEvent(
                    with: .keyDown,
                    location: .zero,
                    modifierFlags: modifiers,
                    timestamp: 0,
                    windowNumber: 0,
                    context: nil,
                    characters: characters,
                    charactersIgnoringModifiers: characters,
                    isARepeat: false,
                    keyCode: keyCode
                )
            )
            #expect(CommandQShortcut.matches(event) == expected, "\(name)")
        }
    }

    /// 종료 **항목**은 남아야 한다 — 없애면 Dock 아이콘을 켠 상태에서 메뉴로 나갈 길이 없다.
    @Test
    func appMenuStillOffersQuitWithoutAShortcut() async throws {
        let menu = try await mainMenu()
        let appMenu = try #require(menu.items.first?.submenu)
        let title = localized("Quit \(appName)")
        let quit = try #require(
            appMenu.items.first { $0.title == title },
            "no Quit item titled \(title) in the app menu"
        )
        #expect(quit.keyEquivalent.isEmpty)
    }

    /// 테두리 없는 패널과 시트·얼럿은 키 윈도우이면서 닫기 단추가 없다 — 부르면 경고음만 난다.
    @Test
    func closeSkipsWindowsThatCannotBeClosed() {
        let closable = SpyWindow(styleMask: [.titled, .closable])
        let fixed = SpyWindow(styleMask: [.borderless])
        defer {
            closable.close()
            fixed.close()
        }

        #expect(WindowCommands.close(closable))
        #expect(!WindowCommands.close(fixed))
        #expect(!WindowCommands.close(nil))

        #expect(closable.wasAskedToClose)
        #expect(!fixed.wasAskedToClose)
    }

    /// `performClose` 가 창까지 갔는지를, 창을 띄우거나 키로 만들지 않고 기록한다.
    private final class SpyWindow: NSWindow, NSWindowDelegate {
        var wasAskedToClose = false

        init(styleMask: NSWindow.StyleMask) {
            super.init(
                contentRect: NSRect(x: 0, y: 0, width: 100, height: 100),
                styleMask: styleMask,
                backing: .buffered,
                defer: true
            )
            // ⚠️ 코드로 만든 `NSWindow` 는 `isReleasedWhenClosed` 가 true 라, ARC 아래에서
            // `performClose` 가 닿는 순간 과다 해제되어 테스트 프로세스가 죽는다.
            isReleasedWhenClosed = false
            delegate = self
        }

        func windowShouldClose(_ sender: NSWindow) -> Bool {
            wasAskedToClose = true
            return true
        }
    }
}
