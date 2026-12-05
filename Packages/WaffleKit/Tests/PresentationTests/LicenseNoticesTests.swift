import Testing
import Presentation

/// 라이선스 면 — 파일 이름 차례로, 앞뒤 빈칸 없이, 빈 것은 빼고, 줄로 가른다.
struct LicenseNoticesTests {
    @Test
    func theTextsGoInFileNameOrderSetApartByRules() {
        let body = LicenseNotices.markdown([
            (name: "Licenses-Other.md", text: "\nOther\n"),
            (name: "Licenses-Empty.md", text: "  \n"),
            (name: "Licenses-KeyboardShortcuts.md", text: "KeyboardShortcuts"),
        ])
        #expect(body == "KeyboardShortcuts\n\n---\n\nOther")
    }

    @Test
    func noneToShowIsNothing() {
        #expect(LicenseNotices.markdown([]) == nil)
        #expect(LicenseNotices.markdown([(name: "Licenses-A.md", text: " ")]) == nil)
    }
}
