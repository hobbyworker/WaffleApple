import Foundation
import Testing
import Presentation

/// `Sites` 는 사이트가 실제로 짓는 경로만 만든다 — 영어는 루트, 한국어는 `/ko/`,
/// 나머지는 영어로 떨어진다. 없는 언어 경로는 404 이고 받아 줄 리다이렉트가 없다.
struct SitesTests {
    private static let host = "https://example.com"

    @Test
    func englishIsServedAtTheRoot() {
        #expect(Sites.url(path: "/", language: "en", host: Self.host)?.absoluteString
                == "https://example.com/")
        #expect(Sites.url(path: "/privacy/", language: "en", host: Self.host)?.absoluteString
                == "https://example.com/privacy/")
    }

    @Test
    func koreanGetsItsOwnPrefix() {
        #expect(Sites.url(path: "/", language: "ko", host: Self.host)?.absoluteString
                == "https://example.com/ko/")
        #expect(Sites.url(path: "/support/", language: "ko", host: Self.host)?.absoluteString
                == "https://example.com/ko/support/")
    }

    /// 대소문자가 섞인 로케일은 **소문자 경로**로 간다. 사이트가 소문자로 짓고
    /// GitHub Pages 는 대소문자를 구분하므로, 여기서 낮추지 않으면 404 다.
    @Test
    func aMixedCaseLocaleGetsALowercasePath() {
        for (language, path) in [("zh-Hans", "zh-hans"), ("pt-BR", "pt-br"),
                                 ("es-419", "es-419"), ("ja", "ja")] {
            #expect(Sites.url(path: "/support/", language: language, host: Self.host)?.absoluteString
                    == "https://example.com/\(path)/support/", "\(language)")
        }
    }

    /// 포르투갈의 포르투갈어는 사이트가 `pt` 로 짓는다 — 소문자로만 바꾸면 `/pt-pt/` 라 404 다.
    /// 브라질의 것은 그대로 `/pt-br/`.
    @Test
    func portugalsPortugueseIsTheSitesPlainPt() {
        #expect(Sites.url(path: "/support/", language: "pt-PT", host: Self.host)?.absoluteString
                == "https://example.com/pt/support/")
        #expect(Sites.url(path: "/", language: "pt-PT", host: Self.host)?.absoluteString
                == "https://example.com/pt/")
        #expect(Sites.url(path: "/support/", language: "pt-BR", host: Self.host)?.absoluteString
                == "https://example.com/pt-br/support/")
    }

    /// 사이트 주소가 없는 빌드는 링크를 만들지 않는다.
    @Test
    func noSiteMeansNoLink() {
        #expect(Sites.url(path: "/support/", language: "ko", host: "") == nil)
    }

    /// 사이트가 짓지 않는 언어와 언어 없음은 영어(접두어 없음)로 간다.
    @Test
    func anUnpublishedLanguageFallsBackToEnglish() {
        for language in ["eo", "cs", nil] as [String?] {
            #expect(Sites.url(path: "/support/", language: language, host: Self.host)?.absoluteString
                    == "https://example.com/support/",
                    "\(language ?? "nil")")
        }
    }
}
