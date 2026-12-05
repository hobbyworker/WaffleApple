import CoreGraphics
import Domain
import PortFakes
import Testing

/// 격자 · 여백 · 패널 · 단축키 설정 — 처음 값, 사용자가 둔 값, 그리고 배치와 패널이 그것으로 만드는 것.
@MainActor
struct GridSettingsTests {
    private let store = FakeSettings()
    private var settings: GridSettings { GridSettings(store: store) }

    @Test
    func nothingStoredReadsAsTheDefaults() {
        let settings = settings
        #expect(settings.defaultGrid == GridSize(columns: 6, rows: 6))
        #expect(settings.panelGrid == GridSize(columns: 6, rows: 6))
        #expect(settings.lastLayoutGrid == GridSize(columns: 6, rows: 6))
        #expect(settings.margins == .none)
        #expect(settings.keepsPanelOpen && settings.showsResizePreview)
        #expect(!settings.startsWithDefaultGrid && !settings.showsGridControls && !settings.cyclesScreens)
        #expect(settings.gridOpacity == 0.8 && settings.backgroundOpacity == 1)
        #expect([settings.marginTop, settings.marginLeft, settings.marginBottom, settings.marginRight,
                 settings.gapHorizontal, settings.gapVertical].allSatisfy { $0 == 10 })
    }

    /// 패널은 지난번 격자로 열린다 — "이 격자로 시작"을 켜면 설정 ▸ 격자의 것으로. 지난 격자가 없으면 그것도 설정의 것이다.
    @Test
    func thePanelOpensWithTheLastGridUnlessTheDefaultIsFixed() {
        let settings = settings
        settings.columns = 4
        settings.rows = 3
        #expect(settings.panelGrid == GridSize(columns: 4, rows: 3))
        settings.lastGrid = GridSize(columns: 8, rows: 2)
        #expect(store.ints[.lastColumns] == 8 && store.ints[.lastRows] == 2)
        #expect(settings.panelGrid == GridSize(columns: 8, rows: 2))
        settings.startsWithDefaultGrid = true
        #expect(settings.panelGrid == GridSize(columns: 4, rows: 3))
    }

    /// 저장된 격자가 범위를 벗어나도 칸은 1…12 다.
    @Test
    func aStoredGridOutsideOneToTwelveIsHeldToIt() {
        store.set(40, for: .columns)
        store.set(0, for: .rows)
        #expect(settings.defaultGrid == GridSize(columns: 12, rows: 1))
        #expect(settings.columns == 12 && settings.rows == 1)   // 설정 창도 그 안의 값을 받는다
    }

    /// 화면 가장자리와 창 사이는 따로 켠다 — 켜지 않은 부분은 0 이고, 처음 값은 10 이다.
    @Test
    func edgesAndGapsSwitchOnApartWithTenAsTheDefault() {
        let settings = settings
        settings.marginLeft = 30
        #expect(settings.margins == .none)
        settings.edgeMarginsEnabled = true
        #expect(settings.margins == GridMargins(top: 10, left: 30, bottom: 10, right: 10, horizontalGap: 0, verticalGap: 0))
        settings.edgeMarginsEnabled = false
        settings.gapsEnabled = true
        settings.gapVertical = 4
        #expect(settings.margins == GridMargins(top: 0, left: 0, bottom: 0, right: 0, horizontalGap: 10, verticalGap: 4))
    }

    /// 여백은 0…200 이다 — 둘 때 그 안으로 들이고, 읽을 때도 배치에 쓸 때도 그 안이다(손으로 고친 값).
    @Test
    func aMarginIsHeldToZeroToTwoHundred() {
        let settings = settings
        settings.edgeMarginsEnabled = true
        settings.marginTop = 300
        settings.marginLeft = -5
        #expect(settings.marginTop == 200 && settings.marginLeft == 0)
        #expect(settings.margins.top == 200)
        #expect(settings.margins.left == 0)
        store.ints[.marginBottom] = 999
        store.ints[.gapVertical] = -3
        #expect(settings.marginBottom == 200 && settings.gapVertical == 0)
        #expect(settings.margins.bottom == 200)
    }

    /// 둔 값은 그 부분을 켰든 껐든 둔 그대로 읽힌다 — 배치에 쓰이는 것만 켠 부분이다.
    @Test
    func aMarginReadsAsSetWhetherOrNotItsPartIsOn() {
        let settings = settings
        #expect(settings.gapHorizontal == 10)
        settings.gapHorizontal = 30
        #expect(settings.gapHorizontal == 30)
        #expect(settings.margins.horizontalGap == 0)
        settings.marginTop = 150
        #expect(settings.marginTop == 150)
    }

    /// 투명도는 30…100 % 다 — 저장된 값이 벗어나도(손으로 고친 파일) 그 안으로 읽고, 둘 때도 그 안으로 들인다.
    @Test
    func opacityIsHeldToThirtyToAHundredPercent() {
        let settings = settings
        store.doubles[.gridOpacity] = 0.1
        store.doubles[.backgroundOpacity] = 3
        #expect(settings.gridOpacity == 0.3)
        #expect(settings.backgroundOpacity == 1)
        settings.gridOpacity = 0.05
        #expect(store.doubles[.gridOpacity] == 0.3)
    }

    /// 새 배치는 마지막으로 저장한 배치의 격자에서 시작한다 — 저장한 적이 없으면 설정 ▸ 격자의 것.
    @Test
    func aNewLayoutStartsOnTheDefaultGridUntilOneIsSaved() {
        let settings = settings
        settings.columns = 5
        #expect(settings.lastLayoutGrid == GridSize(columns: 5, rows: 6))
        settings.lastLayoutGrid = GridSize(columns: 2, rows: 9)
        #expect(store.ints[.lastLayoutColumns] == 2 && store.ints[.lastLayoutRows] == 9)
        #expect(settings.lastLayoutGrid == GridSize(columns: 2, rows: 9))
    }

    /// 바뀌면 곧바로 듣고, 그만두면 더 듣지 않는다.
    @Test
    func aChangeIsAnnounced() {
        let settings = settings
        var heard = 0
        let watch = settings.watchChanges { heard += 1 }
        settings.keepsPanelOpen = false
        store.changedElsewhere()
        #expect(heard == 2)
        watch.cancel()
        settings.keepsPanelOpen = true
        #expect(heard == 2)
    }
}
