import Foundation
import SwiftUI
import Testing
@testable import Waffle

/// 저장소 밖의 설정 면 — 무엇이 들어갈지는 컴파일할 때 정해진다(`BrandComposition`). 이 트리의 것은
/// 아무것도 더하지 않고, 면을 주는 쪽이 있으면 그 면과 키가 그대로 건너온다.
struct ExtraPanesTests {
    private static let home = URL(string: "https://example.com/")

    /// 칸이 값을 두는 곳 — 시험만의 것.
    private final class Kept: ExtraPaneSettings {
        var strings: [String: String] = [:]
        func string(forKey key: String) -> String? { strings[key] }
        func setString(_ value: String, forKey key: String) { strings[key] = value }
        func bool(forKey key: String) -> Bool? { nil }
        func setBool(_ value: Bool, forKey key: String) {}
        func int(forKey key: String) -> Int? { nil }
        func setInt(_ value: Int, forKey key: String) {}
        func removeValue(forKey key: String) { strings[key] = nil }
    }

    /// 면을 하나 주는 쪽 — 시험만의 것.
    private enum OnePane: ExtraPaneProvider {
        static func panes(in context: ExtraPaneContext) -> [ExtraPane] {
            context.settings.setString(context.baseName ?? "", forKey: "extra.value")
            return [ExtraPane(id: "extra", title: context.appName, systemImage: "star", color: .blue,
                              content: { AnyView(EmptyView()) })]
        }

        nonisolated static var keptKeys: [String] { ["extra.value"] }
        nonisolated static var archivedStringKeys: [String] { ["extra.value"] }
    }

    @Test
    func thisTreeAddsNothing() {
        let panes = ExtraPanes(provider: BrandComposition.extraPaneProvider, settings: Kept(), baseName: "App")
        #expect(panes.panes(appName: "App", sharedHomePage: Self.home).isEmpty)
        #expect(panes.archivedStringKeys.isEmpty)
    }

    @Test
    func aProvidersPanesAndKeysComeThrough() {
        let kept = Kept()
        let panes = ExtraPanes(provider: OnePane.self, settings: kept, baseName: "Base")
        #expect(panes.panes(appName: "App", sharedHomePage: Self.home).map(\.id) == ["extra"])
        #expect(panes.panes(appName: "App", sharedHomePage: Self.home).map(\.title) == ["App"])
        #expect(kept.strings["extra.value"] == "Base")
        #expect(panes.archivedStringKeys == ["extra.value"])
    }

    /// 설정 창이 연 면을 두는 이름 — 앞선 판들이 쓴 그대로다. 바꾸면 사용자가 열어 둔 면을 잊는다.
    @Test
    func theOpenPaneIsKeptUnderTheNameEarlierVersionsUsed() {
        #expect(PreferenceTab.storageKey == "preferenceTab")
    }
}
