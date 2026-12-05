import Testing
@testable import Waffle

/// 라이선스 파일이 번들에 들어갔는지. `Resources/Licenses/` 가 빠지면 시트는 에러 없이
/// "(license files not found in bundle)" 한 줄로 비어 버린다.
struct LicensesTests {
    @Test
    func everyPackageLicenseIsBundled() {
        let markdown = Licenses.markdown
        #expect(markdown.contains("## KeyboardShortcuts"))
        #expect(markdown.contains("Permission is hereby granted"))
    }
}
