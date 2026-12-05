import DataLayer
import Domain
import Foundation
import PortFakes
import Testing

/// 모서리 자리 목록 — 자리마다 JSON 하나, 앞선 판들이 쓴 이름과 꼴 그대로.
@MainActor
struct CornerPaletteRepositoryTests {
    private static let names: [(ScreenSpot, String)] = [
        (.topLeft, "cornerPalette.topLeft"), (.top, "cornerPalette.top"), (.topRight, "cornerPalette.topRight"),
        (.left, "cornerPalette.left"), (.right, "cornerPalette.right"),
        (.bottomLeft, "cornerPalette.bottomLeft"), (.bottomRight, "cornerPalette.bottomRight"),
    ]

    @Test
    func eachSpotRoundTripsUnderItsOwnName() {
        #expect(Self.names.count == ScreenSpot.allCases.count)
        withScratchDefaults { defaults, _ in
            let repository = UserDefaultsCornerPaletteRepository(defaults: defaults)
            for (spot, key) in Self.names {
                #expect(repository.items(at: spot) == nil, "\(key)")
                let items = spot.defaultItems()
                repository.save(items, at: spot)
                #expect(defaults.data(forKey: key) != nil, "\(key)")
                #expect(repository.items(at: spot) == KeptList(elements: items, hasUnreadable: false), "\(key)")
                repository.keepAside(at: spot)
                #expect(defaults.data(forKey: key + ".unreadable") == defaults.data(forKey: key), "\(key)")
                repository.remove(at: spot)
                #expect(defaults.object(forKey: key) == nil, "\(key)")
                #expect(defaults.data(forKey: key + ".unreadable") != nil, "\(key)")
            }
        }
    }

    /// 읽지 못하는 값은 자리가 하나도 없는 목록으로 읽되 읽지 못했다고 알린다 — Domain 이 처음 목록을 편다. 옆에 두면 그
    /// 값이 그대로 제 이름 아래로 간다.
    @Test
    func anUnreadableListHasNoPlacesAndIsKeptAsideAsItIs() {
        withScratchDefaults { defaults, _ in
            let junk = Data("not json".utf8)
            defaults.set(junk, forKey: "cornerPalette.left")
            let repository = UserDefaultsCornerPaletteRepository(defaults: defaults)
            #expect(repository.items(at: .left) == KeptList(elements: [], hasUnreadable: true))
            repository.keepAside(at: .left)
            #expect(defaults.data(forKey: "cornerPalette.left.unreadable") == junk)
        }
    }

    /// 앞선 판들이 쓴 JSON 을 그대로 읽고, 같은 꼴로 쓴다. 범위를 벗어난 격자는 1…12 로, 0 칸 폭은 1 칸으로 읽는다.
    @Test
    func theJSONIsTheOneEarlierVersionsWrote() throws {
        let earlier = #"[{"area":{"columnSpan":1,"rowSpan":1,"column":1,"row":0},"grid":{"columns":2,"rows":2},"id":"11111111-2222-4333-8444-555555555555"},{"area":{"columnSpan":1,"rowSpan":1,"column":0,"row":0},"grid":{"columns":1,"rows":1},"id":"AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE"}]"#
        try withScratchDefaults { defaults, _ in
            defaults.set(Data(earlier.utf8), forKey: "cornerPalette.topRight")
            let repository = UserDefaultsCornerPaletteRepository(defaults: defaults)
            let kept = try #require(repository.items(at: .topRight))
            #expect(!kept.hasUnreadable)
            let items = kept.elements
            #expect(items.map(\.id.uuidString) == ["11111111-2222-4333-8444-555555555555",
                                                   "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE"])
            #expect(items.map(\.grid) == [GridSize(columns: 2, rows: 2), GridSize(columns: 1, rows: 1)])
            repository.save(items, at: .topRight)
            let written = try JSONSerialization.jsonObject(with: try #require(defaults.data(forKey: "cornerPalette.topRight")))
            #expect((written as? NSArray) == (try JSONSerialization.jsonObject(with: Data(earlier.utf8)) as? NSArray))

            let odd = #"[{"id":"11111111-2222-4333-8444-555555555555","grid":{"columns":20,"rows":0},"area":{"column":-1,"row":0,"columnSpan":0,"rowSpan":3}}]"#
            defaults.set(Data(odd.utf8), forKey: "cornerPalette.top")
            let item = try #require(repository.items(at: .top)?.elements.first)
            #expect(item.grid == GridSize(columns: 12, rows: 1))
            #expect(item.area == GridArea(column: -1, row: 0, columnSpan: 1, rowSpan: 3))
        }
    }

    /// Windows 판과 같이 읽는다 — id 가 없는 자리는 그 모서리와 차례의 id 를 받아(Domain 의 `keptItems`) 다시 읽어도 같은
    /// 정체이고, 소수로 적힌 수는 가까운 정수로(반은 짝수로). 격자나 영역을 읽지 못하는 자리만 빠지고 나머지는 그대로다 — 빠진
    /// 것이 있다고 알린다.
    @Test
    func aPlaceWithoutAnIdIsGivenOneAndAnUnreadablePlaceIsLeftOut() throws {
        try withScratchDefaults { defaults, _ in
            let repository = UserDefaultsCornerPaletteRepository(defaults: defaults)
            let noId = #"[{"grid":{"columns":2.0,"rows":2},"area":{"column":0.5,"row":1.5,"columnSpan":1,"rowSpan":1}}]"#
            defaults.set(Data(noId.utf8), forKey: "cornerPalette.left")
            let item = try #require(repository.items(at: .left)?.elements.first)
            #expect(item.id.uuidString == "E0000000-0000-4000-8000-000300000000")
            defaults.set(8, forKey: "grid.columns")
            #expect(repository.items(at: .left)?.elements.first == item)
            #expect(item.grid == GridSize(columns: 2, rows: 2))
            #expect(item.area == GridArea(column: 0, row: 2, columnSpan: 1, rowSpan: 1))
            let oneUnreadable = #"[{"id":"11111111-2222-4333-8444-555555555555","grid":{"columns":2,"rows":2},"area":{"column":0,"row":0,"columnSpan":1,"rowSpan":1}},{"grid":{"columns":2}}]"#
            defaults.set(Data(oneUnreadable.utf8), forKey: "cornerPalette.right")
            let right = try #require(repository.items(at: .right))
            #expect(right.hasUnreadable)
            #expect(right.elements.map(\.id.uuidString) == ["11111111-2222-4333-8444-555555555555"])
        }
    }
}
