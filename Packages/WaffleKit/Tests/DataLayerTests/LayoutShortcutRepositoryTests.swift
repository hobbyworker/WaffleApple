import Foundation
import Testing
import DataLayer
import Domain
import PortFakes

/// 배치 목록의 저장 → 불러오기 왕복. 앱의 진짜 설정을 건드리지 않도록 `withScratchDefaults`.
@MainActor
struct LayoutShortcutRepositoryTests {
    @Test
    func layoutsSurviveARoundTrip() {
        withScratchDefaults { defaults, _ in
            let repository = UserDefaultsLayoutShortcutRepository(defaults: defaults)
            let layouts = [
                LayoutShortcut(id: UUID(), name: "왼쪽 절반", grid: GridSize(columns: 6, rows: 4),
                               area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4),
                               isEnabled: true, isGlobal: true),
                LayoutShortcut(id: UUID(), name: "가운데", grid: GridSize(columns: 10, rows: 9),
                               area: GridArea(column: 3, row: 2, columnSpan: 4, rowSpan: 5),
                               isEnabled: false, isGlobal: false),
            ]
            repository.save(layouts)
            #expect(repository.load() == KeptList(elements: layouts, hasUnreadable: false))
        }
    }

    @Test
    func nothingSavedLoadsAsEmpty() {
        withScratchDefaults { defaults, _ in
            #expect(UserDefaultsLayoutShortcutRepository(defaults: defaults).load() == KeptList(elements: [], hasUnreadable: false))
        }
    }

    /// 읽지 못하는 값은 빈 목록으로 읽되 읽지 못했다고 알리고, 지우지 않는다 — 새 판이 쓴 것을 옛 판이 지우면 안 된다. 옆에
    /// 두면 그 값이 그대로 제 이름 아래로 간다 — 같은 값은 한 번, 다른 값은 그다음 이름으로. 저장은 옆에 둔 것을 건드리지 않는다.
    @Test
    func anUnreadableBlobIsKeptAsideAsItIs() {
        withScratchDefaults { defaults, _ in
            let junk = Data("not json".utf8)
            defaults.set(junk, forKey: "layoutShortcuts")
            let repository = UserDefaultsLayoutShortcutRepository(defaults: defaults)
            #expect(repository.load() == KeptList(elements: [], hasUnreadable: true))
            #expect(defaults.data(forKey: "layoutShortcuts") == junk)
            repository.keepAside()
            repository.keepAside()
            #expect(defaults.data(forKey: "layoutShortcuts.unreadable") == junk)
            #expect(defaults.object(forKey: "layoutShortcuts.unreadable-2") == nil)

            defaults.set("not a blob", forKey: "layoutShortcuts")
            #expect(repository.load() == KeptList(elements: [], hasUnreadable: true))
            repository.keepAside()
            #expect(defaults.string(forKey: "layoutShortcuts.unreadable-2") == "not a blob")

            repository.save([])
            #expect(repository.load() == KeptList(elements: [], hasUnreadable: false))
            #expect(defaults.data(forKey: "layoutShortcuts.unreadable") == junk)
        }
    }

    /// 앞선 판들이 쓴 JSON 을 그대로 읽고, 같은 꼴로 쓴다 — 같은 키, 같은 값. (키의 순서는 그때도 정해져 있지 않았다.)
    @Test
    func theJSONIsTheOneEarlierVersionsWrote() throws {
        let earlier = #"[{"id":"6F1C2A43-8E0B-4C55-9B7D-2D3E4F506172","name":"왼쪽 절반","area":{"row":0,"columnSpan":3,"rowSpan":4,"column":0},"isEnabled":true,"isGlobal":true,"grid":{"rows":4,"columns":6}},{"grid":{"columns":10,"rows":9},"area":{"row":2,"columnSpan":4,"column":3,"rowSpan":5},"id":"0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9","isEnabled":false,"name":"Middle \"q\"","isGlobal":false}]"#
        try withScratchDefaults { defaults, _ in
            defaults.set(Data(earlier.utf8), forKey: "layoutShortcuts")
            let repository = UserDefaultsLayoutShortcutRepository(defaults: defaults)
            let layouts = repository.load().elements
            #expect(!repository.load().hasUnreadable)
            #expect(layouts == [
                LayoutShortcut(id: try #require(UUID(uuidString: "6F1C2A43-8E0B-4C55-9B7D-2D3E4F506172")), name: "왼쪽 절반",
                               grid: GridSize(columns: 6, rows: 4),
                               area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4), isEnabled: true, isGlobal: true),
                LayoutShortcut(id: try #require(UUID(uuidString: "0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9")), name: "Middle \"q\"",
                               grid: GridSize(columns: 10, rows: 9),
                               area: GridArea(column: 3, row: 2, columnSpan: 4, rowSpan: 5), isEnabled: false, isGlobal: false),
            ])
            repository.save(layouts)
            let written = try JSONSerialization.jsonObject(with: try #require(defaults.data(forKey: "layoutShortcuts")))
            let expected = try JSONSerialization.jsonObject(with: Data(earlier.utf8))
            #expect((written as? NSArray) == (expected as? NSArray))
        }
    }

    /// Windows 판과 같이 읽는다 — 이름이나 스위치가 빠졌거나 다른 종류면 Domain 의 뜻(이름은 빈칸, 켬 · 전역), 소수로 적힌 수는 가까운
    /// 정수로. id · 격자 · 영역을 읽지 못하는 배치만 빠지고 나머지는 그대로다 — 빠진 것이 있다고 알린다.
    @Test
    func aLayoutMissingAFieldReadsAsTheDomainSays() throws {
        let kept = #"[{"id":"6F1C2A43-8E0B-4C55-9B7D-2D3E4F506172","grid":{"columns":6,"rows":4},"area":{"column":0,"row":0,"columnSpan":3,"rowSpan":4}},{"name":"no id","grid":{"columns":2,"rows":1},"area":{"column":0,"row":0,"columnSpan":1,"rowSpan":1},"isEnabled":true,"isGlobal":true},{"id":"0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9","name":"Half","grid":{"columns":2.0,"rows":1},"area":{"column":0.5,"row":0,"columnSpan":1,"rowSpan":1},"isEnabled":"yes","isGlobal":false}]"#
        let first = try #require(UUID(uuidString: "6F1C2A43-8E0B-4C55-9B7D-2D3E4F506172"))
        let third = try #require(UUID(uuidString: "0A1B2C3D-4E5F-4061-8293-A4B5C6D7E8F9"))
        withScratchDefaults { defaults, _ in
            defaults.set(Data(kept.utf8), forKey: "layoutShortcuts")
            #expect(UserDefaultsLayoutShortcutRepository(defaults: defaults).load() == KeptList(elements: [
                LayoutShortcut(id: first, name: "", grid: GridSize(columns: 6, rows: 4),
                               area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4), isEnabled: true, isGlobal: true),
                LayoutShortcut(id: third, name: "Half", grid: GridSize(columns: 2, rows: 1),
                               area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1), isEnabled: true, isGlobal: false),
            ], hasUnreadable: true))
        }
    }
}
