import Foundation
import Presentation
import Testing
@testable import Waffle

/// 언어 선택 목록과 번들에 실제로 든 로케일은 같아야 한다. 어긋나면 고른 언어가
/// 조용히 영어로 떨어지거나, 든 언어를 고를 길이 없다.
struct UILanguageTests {
    /// 번들의 `en` 은 Base 로케일이라 목록의 `en` 과 짝이 맞는다.
    private var bundled: Set<String> {
        Set(Bundle.main.localizations).subtracting(["Base"])
    }

    @Test
    func everyOfferedLanguageIsInTheBundle() {
        let offered = Set(UILanguage.codes)
        #expect(offered.subtracting(bundled).isEmpty,
                "고를 수는 있는데 번들에 없다 — 영어로 떨어진다: \(offered.subtracting(bundled).sorted())")
    }

    @Test
    func everyBundledLanguageIsOffered() {
        let offered = Set(UILanguage.codes)
        #expect(bundled.subtracting(offered).isEmpty,
                "번들에 있는데 고를 길이 없다: \(bundled.subtracting(offered).sorted())")
    }

    @Test
    func theListHasNoDuplicatesAndNamesAreNotEmpty() {
        let codes = UILanguage.codes
        #expect(Set(codes).count == codes.count)
        #expect(codes.allSatisfy { UILanguage.name(of: $0) != $0 && !UILanguage.name(of: $0).trimmingCharacters(in: .whitespaces).isEmpty })
    }
}
