import Testing
import Presentation

/// ⌘Q 는 앞의 창만 닫는다 — 어떤 키 입력이 ⌘Q 인가.
struct CommandQChordTests {
    /// 조합키는 넷(⌘⇧⌥⌃)만 따진다 — 넓게 보면 ⌃⌘Q 까지 삼킨다. 문자가 먼저이고 키의 자리는
    /// **문자가 ASCII 가 아닐 때만** 본다.
    @Test
    func onlyPlainCommandQIsCommandQ() {
        let qKey = CommandQChord.qKeyCode
        let wKey: UInt16 = 0x0D            // kVK_ANSI_W
        let quoteKey: UInt16 = 0x27        // kVK_ANSI_Quote — Dvorak 에서 q 가 앉는 자리
        let cases: [(String, CommandQChord.Modifiers, String, UInt16, Bool)] = [
            ("⌘Q", .command, "q", qKey, true),
            ("⌘Q (대문자)", .command, "Q", qKey, true),
            ("⌘Q (한글 입력기 — 문자가 ㅂ 로 온다)", .command, "ㅂ", qKey, true),
            ("⌘Q (러시아어 배열 — 문자가 й 로 온다)", .command, "й", qKey, true),
            ("Dvorak — q 가 앉은 자리(문자가 q)", .command, "q", quoteKey, true),
            ("Dvorak — ANSI Q 자리지만 문자는 '", .command, "'", qKey, false),
            ("⇧⌘Q", [.command, .shift], "q", qKey, false),
            ("⌥⌘Q", [.command, .option], "q", qKey, false),
            ("⌃⌘Q", [.command, .control], "q", qKey, false),
            ("⌘W", .command, "w", wKey, false),
            ("맨 q", [], "q", qKey, false),
        ]
        for (name, modifiers, typed, keyCode, expected) in cases {
            #expect(CommandQChord.matches(modifiers: modifiers, typed: typed, keyCode: keyCode) == expected, "\(name)")
        }
    }
}
