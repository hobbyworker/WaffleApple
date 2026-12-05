import Domain
import Foundation
import PortFakes
import Testing

/// 설정 ▸ 모서리 — 스위치, 그리고 자리마다 펼칠 것: 처음 목록, 읽을 수 있는 것, 15개까지. 읽지 못하는 것은 덮기 전에 옆에 둔다.
@MainActor
struct CornerPaletteSettingsTests {
    private let store = FakeSettings()
    private let places = FakeCornerPlaces()
    private var settings: CornerPaletteSettings { CornerPaletteSettings(store: store, places: places, newID: UUID.init) }

    private func item(_ columns: Int, _ rows: Int) -> CornerPaletteItem {
        let grid = GridSize(columns: columns, rows: rows)
        return CornerPaletteItem(id: UUID(), grid: grid, area: grid.everything)
    }

    /// 아무것도 두지 않았으면 켜져 있고, 두지 않았거나 남긴 것을 하나도 읽지 못하는 자리는 처음 목록을 편다 — 빈 목록이 아니다.
    @Test
    func nothingStoredIsTheSpotsDefaults() {
        let settings = settings
        #expect(settings.isEnabled)
        #expect(settings.items(at: .left).map(\.area) == ScreenSpot.left.defaultItems().map(\.area))
        places.unreadable = [.left]
        #expect(settings.items(at: .left).map(\.area) == ScreenSpot.left.defaultItems().map(\.area))
    }

    /// 읽지 못하는 것을 남긴 자리는 읽을 수 있는 것을 편다. 그 자리를 고치거나 처음 목록으로 돌리기 전에 남긴 목록을 옆에
    /// 둔다 — 덮기 전에 한 번, 그렇다고 알리며(개발자 로그). 다 읽히는 자리는 옆에 두지 않는다.
    @Test
    func whatCantBeReadIsKeptAsideBeforeASpotIsWrittenOver() {
        let settings = settings
        var keptAside: [ScreenSpot] = []
        settings.onKeptAside = { keptAside.append($0) }
        let readable = item(3, 1)
        places.kept[.left] = [readable]
        places.unreadable = [.left, .right]
        #expect(settings.items(at: .left) == [readable])
        settings.setItems([readable, item(2, 2)], at: .left)
        settings.setItems([readable], at: .left)
        #expect(places.steps[.left] == [.keepAside, .save, .save])
        settings.restoreDefaultItems(at: .right)
        #expect(places.steps[.right] == [.keepAside, .remove])
        #expect(keptAside == [.left, .right])
        settings.setItems([], at: .top)
        settings.restoreDefaultItems(at: .top)
        #expect(places.steps[.top] == [.save, .remove])
    }

    @Test
    func theSwitchIsKept() {
        let settings = settings
        settings.isEnabled = false
        #expect(store.bools[.cornerPaletteEnabled] == false)
        #expect(!settings.isEnabled)
    }

    @Test
    func aSpotsPlacesComeBackAsTheyWereSaved() {
        let settings = settings
        let saved = [CornerPaletteItem(id: UUID(), grid: GridSize(columns: 3, rows: 1), area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)),
                     CornerPaletteItem(id: UUID(), grid: GridSize(columns: 4, rows: 4), area: GridArea(column: 1, row: 1, columnSpan: 2, rowSpan: 2))]
        settings.setItems(saved, at: .right)
        #expect(settings.items(at: .right) == saved)
    }

    /// 한 자리에 15개까지 — 설정 창의 두 줄에서 마지막 칸은 늘 더하기다. 저장하는 쪽도, 읽는 쪽도 넘지 않는다.
    @Test
    func aSpotHoldsFifteenPlacesAtMost() {
        let settings = settings
        let many = (1...20).map { item(($0 % 12) + 1, 1) }
        settings.setItems(many, at: .top)
        #expect(places.kept[.top]?.count == 15)
        places.kept[.top] = many
        #expect(settings.items(at: .top) == Array(many.prefix(15)))
    }

    /// 빈 목록도 둔 그대로다 — 처음 목록으로 돌리는 것은 되돌리기다.
    @Test
    func anEmptyListIsKeptAndResetBringsTheDefaultsBack() {
        let settings = settings
        settings.setItems([], at: .right)
        #expect(settings.items(at: .right).isEmpty)
        settings.restoreDefaultItems(at: .right)
        #expect(places.kept[.right] == nil)
        #expect(settings.items(at: .right).map(\.area) == ScreenSpot.right.defaultItems().map(\.area))
    }

    /// 처음 목록은 읽을 때마다 같은 정체다 — 연 자리를 저장할 때 그 자리를 다시 찾는다.
    @Test
    func theDefaultsKeepTheirIDsFromOneReadToTheNext() {
        let settings = settings
        for spot in ScreenSpot.allCases {
            #expect(settings.items(at: spot) == settings.items(at: spot))
        }
    }

    /// 처음 목록의 자리마다 제 정체가 있다 — 한 자리 안에서도, 자리끼리도.
    @Test
    func everyDefaultPlaceHasAnIDOfItsOwn() {
        let ids = ScreenSpot.allCases.flatMap { $0.defaultItems().map(\.id) }
        #expect(Set(ids).count == ids.count)
        #expect(ScreenSpot.topLeft.defaultItems()[0].id.uuidString == "D0000000-0000-4000-8000-000000000000")
        #expect(ScreenSpot.bottomRight.defaultItems()[3].id.uuidString == "D0000000-0000-4000-8000-000000000603")
    }

    /// 새 자리는 마지막 자리의 격자 위에 — 없으면 2 × 2 — 전체를 덮고, 새 id 를 갖는다.
    @Test
    func aNewPlaceStartsOnTheLastPlacesGrid() {
        let last = item(3, 2)
        let given = UUID()
        let settings = CornerPaletteSettings(store: store, places: places, newID: { given })
        let next = settings.newItem(after: [item(2, 1), last])
        #expect(next.grid == last.grid && next.area == last.grid.everything && next.id == given)
        let first = settings.newItem(after: [])
        #expect(first.grid == GridSize(columns: 2, rows: 2) && first.area == first.grid.everything)
    }
}
