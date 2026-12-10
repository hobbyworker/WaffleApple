import CoreGraphics
import Foundation
import Testing
import Domain
import PortFakes

/// 모서리 팔레트 — 어느 자리(네 모서리와 위 · 왼쪽 · 오른쪽 가장자리)에서 열리는지, 무엇을 펼치는지,
/// 창을 어디로 보내는지.
@MainActor
struct CornerPaletteTests {
    private let primary = ScreenArrangementTests.primary   // 1920×1080, 작업 영역 y 25…1080
    private let all = [ScreenArrangementTests.primary, ScreenArrangementTests.right,
                       ScreenArrangementTests.left]

    // MARK: - 자리

    private static let twoByTwo = GridSize(columns: 2, rows: 2)

    private func area(_ c: Int, _ r: Int, _ w: Int, _ h: Int) -> GridArea {
        GridArea(column: c, row: r, columnSpan: w, rowSpan: h)
    }

    /// 처음 값은 그 영역을 가장 단순하게 그리는 격자 위에 있다 — 4분의 1(2 × 2) · 위나 아래 절반(1 × 2) ·
    /// 옆 절반(2 × 1) · 화면 전체(1 × 1).
    @Test
    func eachCornerStartsWithItsQuarterThenItsHalvesThenTheWholeArea() {
        let grids = [Self.twoByTwo, GridSize(columns: 1, rows: 2), GridSize(columns: 2, rows: 1), GridSize(columns: 1, rows: 1)]
        for corner in ScreenSpot.allCases where corner.isCorner {
            #expect(corner.defaultItems().map(\.grid) == grids)
        }
        #expect(ScreenSpot.topLeft.defaultItems().map(\.area)
                == [area(0, 0, 1, 1), area(0, 0, 1, 1), area(0, 0, 1, 1), area(0, 0, 1, 1)])
        #expect(ScreenSpot.bottomRight.defaultItems().map(\.area)
                == [area(1, 1, 1, 1), area(0, 1, 1, 1), area(1, 0, 1, 1), area(0, 0, 1, 1)])
    }

    /// 없음 · 그 모서리의 4분의 1 하나는 macOS 가 이미 하는 일이라 열지 않는다 — 어떤 격자로 그렸든.
    @Test
    func aCornerOpensOnlyWhenItOffersMoreThanTheSystemDoesThere() {
        let quarter = CornerPaletteItem(id: UUID(), grid: Self.twoByTwo, area: area(0, 0, 1, 1))
        let sameOnSixBySix = CornerPaletteItem(id: UUID(), grid: GridSize(columns: 6, rows: 6), area: area(0, 0, 3, 3))
        let otherCorner = CornerPaletteItem(id: UUID(), grid: Self.twoByTwo, area: area(1, 0, 1, 1))
        #expect(!CornerPalette.opens([], at: .topLeft))
        #expect(!CornerPalette.opens([quarter], at: .topLeft))
        #expect(!CornerPalette.opens([sameOnSixBySix], at: .topLeft))
        #expect(CornerPalette.opens([otherCorner], at: .topLeft))
        #expect(CornerPalette.opens([quarter, otherCorner], at: .topLeft))
        #expect(CornerPalette.opens([quarter], at: .topRight))
        for spot in ScreenSpot.allCases {
            #expect(CornerPalette.opens(spot.defaultItems(), at: spot))
        }
    }

    /// 왼쪽 · 오른쪽은 2열의 1칸(절반)과 3열의 1칸(3분의 1), 위는 화면 전체와 2행 중 위 1칸.
    @Test
    func theEdgesStartWithTheirHalvesAndThirdsAndTheTopWithTheWholeAreaAndItsTopHalf() {
        let two = GridSize(columns: 2, rows: 1), three = GridSize(columns: 3, rows: 1)
        #expect(ScreenSpot.left.defaultItems().map(\.grid) == [two, three])
        #expect(ScreenSpot.left.defaultItems().map(\.area) == [area(0, 0, 1, 1), area(0, 0, 1, 1)])
        #expect(ScreenSpot.right.defaultItems().map(\.area) == [area(1, 0, 1, 1), area(2, 0, 1, 1)])
        #expect(ScreenSpot.top.defaultItems().map(\.grid) == [GridSize(columns: 1, rows: 1), GridSize(columns: 1, rows: 2)])
        #expect(ScreenSpot.top.defaultItems().map(\.area) == [area(0, 0, 1, 1), area(0, 0, 1, 1)])
    }

    /// 가장자리도 macOS 가 거기서 주는 것 — 옆 절반 · 화면 전체 — 하나뿐이면 열지 않는다.
    @Test
    func anEdgeOpensOnlyWhenItOffersMoreThanTheSystemDoesThere() {
        let leftHalf = CornerPaletteItem(id: UUID(), grid: GridSize(columns: 6, rows: 1), area: area(0, 0, 3, 1))
        let leftThird = CornerPaletteItem(id: UUID(), grid: GridSize(columns: 6, rows: 1), area: area(0, 0, 2, 1))
        let whole = CornerPaletteItem(id: UUID(), grid: GridSize(columns: 4, rows: 4), area: area(0, 0, 4, 4))
        #expect(!CornerPalette.opens([leftHalf], at: .left))
        #expect(CornerPalette.opens([leftHalf], at: .right))
        #expect(CornerPalette.opens([leftThird], at: .left))
        #expect(!CornerPalette.opens([whole], at: .top))
        #expect(CornerPalette.opens([whole], at: .topLeft))
    }

    // MARK: - 모서리

    @Test
    func aCornerIsWhereThePointerStopsAgainstTwoEdges() {
        #expect(CornerPalette.spot(at: CGPoint(x: 0, y: 0), among: all)?.spot == .topLeft)
        #expect(CornerPalette.spot(at: CGPoint(x: 20, y: 10), among: all)?.spot == .topLeft)
        // 맨 오른쪽 · 맨 아래 가장자리 위에 앉은 포인터도.
        #expect(CornerPalette.spot(at: CGPoint(x: 3000, y: 1520), among: all)?.spot == .bottomRight)
        #expect(CornerPalette.spot(at: CGPoint(x: 100, y: 0), among: all)?.spot == .top)     // 모서리가 아니면 위 가장자리
        #expect(CornerPalette.spot(at: CGPoint(x: 960, y: 540), among: all) == nil)
    }

    /// macOS 는 메뉴 막대 바로 아래에서도 위쪽 모서리로 친다. 여기서도 작업 영역의 모서리에서부터 잰다 —
    /// 메뉴 막대 위에서만 열려, 메뉴 막대 아래에 멈추면 macOS 만 반응하던 것.
    @Test
    func aTopCornerReachesJustBelowTheBarAtTheTop() {
        // 주 화면: 메뉴 막대 y 0…25, 작업 영역 y 25…1080
        #expect(CornerPalette.spot(at: CGPoint(x: 5, y: 10), among: [primary])?.spot == .topLeft)      // 메뉴 막대 위
        #expect(CornerPalette.spot(at: CGPoint(x: 5, y: 40), among: [primary])?.spot == .topLeft)      // 메뉴 막대 바로 아래
        #expect(CornerPalette.spot(at: CGPoint(x: 1915, y: 45), among: [primary])?.spot == .topRight)
        #expect(CornerPalette.spot(at: CGPoint(x: 5, y: 60), among: [primary])?.spot == .left)          // 모서리에서 24pt 넘게 — 왼쪽 가장자리
        #expect(CornerPalette.spot(at: CGPoint(x: 12, y: 60), among: [primary]) == nil)                  // 가장자리에서도 떨어지면 아무것도
    }

    /// 위 · 왼쪽 · 오른쪽 가장자리는 모서리가 아닌 곳에서 가장자리에 붙어 있을 때(6pt) — 그 바깥의
    /// 메뉴 막대 · Dock 위도. 아래 가장자리는 없다 — macOS 도 거기서는 아무것도 하지 않는다.
    @Test
    func theLeftRightAndTopEdgesCountWhenThePointerIsAgainstThem() {
        func spot(_ x: CGFloat, _ y: CGFloat) -> ScreenSpot? {
            CornerPalette.spot(at: CGPoint(x: x, y: y), among: [primary])?.spot
        }
        #expect(spot(960, 0) == .top)            // 메뉴 막대 위
        #expect(spot(960, 30) == .top)           // 작업 영역 위 가장자리에서 5pt
        #expect(spot(960, 40) == nil)
        #expect(spot(2, 540) == .left)
        #expect(spot(12, 540) == nil)            // 가장자리에서 떨어져 있다
        #expect(spot(1918, 540) == .right)
        #expect(spot(960, 1079) == nil)          // 아래 가장자리
        #expect(spot(2, 40) == .topLeft)         // 모서리가 먼저다
        #expect(spot(2, 60) == .left)            // 모서리에서 내려오면 왼쪽 가장자리
    }

    /// 옆이나 위아래로 다른 화면이 이어져도 화면마다 네 모서리가 다 있다 — 거기서 멈추면 펼쳐진다.
    @Test
    func everyDisplayHasAllFourCorners() {
        // 주 화면의 왼쪽 아래: 왼쪽 화면(y 180…1080)이 이어지지만 모서리다.
        let bottomLeft = CornerPalette.spot(at: CGPoint(x: 0, y: 1079), among: all)
        #expect(bottomLeft?.spot == .bottomLeft)
        #expect(bottomLeft?.screen.id == ScreenArrangementTests.primary.id)
        // 주 화면의 오른쪽 위: 오른쪽 화면(y -400…1520)이 이어지지만 모서리다.
        let topRight = CornerPalette.spot(at: CGPoint(x: 1919, y: 0), among: all)
        #expect(topRight?.spot == .topRight)
        #expect(topRight?.screen.id == ScreenArrangementTests.primary.id)
        // 경계 위의 점은 그 점이 들어 있는 화면의 것이다 — 오른쪽 화면의 왼쪽 위.
        let corner = CornerPalette.spot(at: CGPoint(x: 1920, y: -400), among: all)
        #expect(corner?.spot == .topLeft)
        #expect(corner?.screen.id == ScreenArrangementTests.right.id)
        // 오른쪽 화면의 왼쪽 아래 — 주 화면 쪽으로 이어지는 높이지만 모서리다.
        #expect(CornerPalette.spot(at: CGPoint(x: 1925, y: 1515), among: all)?.spot == .bottomLeft)
    }

    // MARK: - 끌기와 놓기

    private func makeUseCase(window: CGRect, tiling: FakeTiling = FakeTiling(), store: FakeSettings = FakeSettings(),
                             places: FakeCornerPlaces = FakeCornerPlaces(),
                             mouse: FakeMouse = FakeMouse()) -> (CornerPaletteUseCase, FakeWindows) {
        let windows = FakeWindows(frame: window)
        let useCase = CornerPaletteUseCase(windows: windows, screens: FakeScreens(primary), tiling: tiling, mouse: mouse,
                                           settings: CornerPaletteSettings(store: store, places: places, newID: UUID.init),
                                           grid: GridSettings(store: store))
        return (useCase, windows)
    }

    // MARK: - macOS 배치를 따른다

    /// macOS 의 미리 보기는 맞출 자리보다 15pt 쯤 바깥으로 그려진다 — 어느 쪽에 있는지만 본다.
    private func preview(_ tile: CGRect) -> CGRect { tile.insetBy(dx: -15, dy: -15) }

    /// 미리 보기가 작업 영역의 어느 쪽을 덮는지로 자리를 안다: 4분의 1 은 모서리, 옆 절반은 왼쪽 · 오른쪽,
    /// 전체는 위. 크기가 아니라 놓인 곳이라 여백이나 배율이 달라도 같다.
    @Test
    func theSystemsPreviewTellsTheSpotByWhereItSits() {
        func spot(_ tile: CGRect) -> ScreenSpot? {
            CornerPalette.spot(forPreview: preview(tile), among: [primary])?.spot
        }
        #expect(spot(CGRect(x: 0, y: 25, width: 960, height: 1055)) == .left)
        #expect(spot(CGRect(x: 960, y: 25, width: 960, height: 1055)) == .right)
        #expect(spot(CGRect(x: 0, y: 25, width: 960, height: 527)) == .topLeft)
        #expect(spot(CGRect(x: 960, y: 552, width: 960, height: 528)) == .bottomRight)
        #expect(spot(CGRect(x: 0, y: 25, width: 1920, height: 1055)) == .top)
        #expect(spot(CGRect(x: 10, y: 35, width: 1900, height: 1035)) == .top)              // 여백이 있어도
        #expect(spot(CGRect(x: 0, y: 552, width: 1920, height: 528)) == nil)                // 아래 절반은 자리가 없다
    }

    /// macOS 가 배치하는 곳에서는 미리 보기가 뜨기 전에는 아무것도 열지 않는다 — macOS 보다 먼저 열리지 않게.
    /// 미리 보기가 뜨면 그 자리다.
    @Test
    func whereTheSystemTilesTheSpotIsItsPreview() {
        let tiling = FakeTiling()
        let (useCase, _) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), tiling: tiling)
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 400, y: 310)))
        #expect(tiling.watched == 1)                                                        // 끌기가 시작될 때 지금 창들을 적어 둔다
        #expect(useCase.spot(at: CGPoint(x: 2, y: 2)) == nil)                               // 모서리지만 macOS 가 아직이다
        #expect(!useCase.systemPreviewShows)
        tiling.previewFrame = preview(CGRect(x: 0, y: 25, width: 960, height: 1055))
        let found = useCase.spot(at: CGPoint(x: 2, y: 540))
        #expect(found?.spot == .left)
        #expect(found?.bySystem == true)
        #expect(useCase.systemPreviewShows)
    }

    /// macOS 가 배치하지 않는 곳 — 오래된 macOS, 배치를 꺼 둔 경우 — 에서는 포인터가 붙은 자리를 쓴다.
    @Test
    func whereTheSystemDoesNotTileThePointerDecides() {
        let tiling = FakeTiling()
        tiling.untiled = [.top]                                                             // 메뉴 막대로 채우기만 꺼 둔 경우
        let (useCase, _) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), tiling: tiling)
        #expect(useCase.spot(at: CGPoint(x: 960, y: 0))?.spot == .top)
        #expect(useCase.spot(at: CGPoint(x: 960, y: 0))?.bySystem == false)
        #expect(useCase.spot(at: CGPoint(x: 2, y: 2)) == nil)                               // 모서리는 macOS 를 기다린다
        tiling.untiled = Set(ScreenSpot.allCases)                                           // macOS 14
        #expect(useCase.spot(at: CGPoint(x: 2, y: 2))?.spot == .topLeft)
    }

    /// 창은 포인터를 따라 움직여, 끌기를 알았을 때는 누른 자리를 이미 떠났을 수 있다 — 그 자리에는 뒤의 창이나
    /// 바탕화면이 있다. 지금 포인터 자리의 창을 먼저 잡는다.
    @Test
    func aWindowThatLeftThePointPressedIsFoundAtThePointer() {
        let (useCase, windows) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600))
        windows.frame = CGRect(x: 330, y: 330, width: 800, height: 600)                     // 벌써 30pt 따라왔다
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 430, y: 340)))
        #expect(useCase.heldWindow?.frame == CGRect(x: 330, y: 330, width: 800, height: 600))
    }

    /// 끌기가 시작된 곳에서 창을 못 찾았으면 포인터 자리에서 다시 찾는다 — 누른 자리는 다시 묻지 않는다(창이 떠나고
    /// 그 뒤의 것이 남은 자리다).
    @Test
    func aWindowMissedWhereTheDragBeganIsLookedForAtThePointer() {
        let (useCase, windows) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600))
        let frame = windows.frame
        windows.frame = nil                                                                  // 첫 순간에는 AX 가 창을 못 찾는다
        #expect(!useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 400, y: 310)))
        windows.frame = frame.map { $0.offsetBy(dx: -200, dy: 100) }                         // 창이 포인터를 따라왔다
        #expect(!useCase.findHeldWindow(at: CGPoint(x: 400, y: 310)))                        // 누른 자리 — 이제 창 밖
        #expect(useCase.findHeldWindow(at: CGPoint(x: 200, y: 410)))
        #expect(useCase.heldWindow?.frame == CGRect(x: 100, y: 400, width: 800, height: 600))
        windows.frame = CGRect(x: 0, y: 25, width: 800, height: 600)
        #expect(useCase.isMovingHeldWindow(into: .topLeft, of: primary))
    }

    /// 늦게 찾은 창은 움직였을 때만 친다 — 창이 아닌 끌기(바탕화면의 아이콘 · 고르기)가 위에 붙은 창의 제목 띠를 지나 위 자리에서
    /// 멈춰도, macOS 의 미리 보기가 떠 있어도(다른 창을 끄는 중) 열지 않는다. macOS 의 창은 끌기가 시작될 때 적어 둔다.
    @Test
    func aWindowFoundLateCountsOnlyOnceItHasMoved() {
        let tiling = FakeTiling()
        let (useCase, windows) = makeUseCase(window: CGRect(x: 0, y: 25, width: 800, height: 600), tiling: tiling)
        #expect(!useCase.dragBegan(pressedAt: CGPoint(x: 1500, y: 900), pointer: CGPoint(x: 1500, y: 900)))
        #expect(tiling.watched == 1)
        #expect(useCase.findHeldWindow(at: CGPoint(x: 400, y: 40)))                         // 제목 띠를 지난다
        #expect(tiling.watched == 1)
        let byPointer = SpotFound(spot: .topLeft, screen: primary, bySystem: false)
        let bySystem = SpotFound(spot: .topLeft, screen: primary, bySystem: true)
        #expect(!useCase.carriesHeldWindow(into: byPointer))
        #expect(!useCase.carriesHeldWindow(into: bySystem))
        windows.frame = CGRect(x: -150, y: 25, width: 800, height: 600)                      // 끌려 왔다
        #expect(useCase.carriesHeldWindow(into: byPointer))
        #expect(useCase.carriesHeldWindow(into: bySystem))
    }

    @Test
    func onlyADragThatMovesTheWindowCounts() {
        let (useCase, windows) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600))
        #expect(!useCase.dragBegan(pressedAt: CGPoint(x: 10, y: 10), pointer: CGPoint(x: 10, y: 10)))      // 창 밖에서 시작한 끌기
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 400, y: 310)))
        #expect(!useCase.isMovingHeldWindow(into: .bottomRight, of: primary))                        // 아직 그대로
        windows.frame = CGRect(x: 301, y: 300, width: 800, height: 600)
        #expect(!useCase.isMovingHeldWindow(into: .bottomRight, of: primary))                        // 반올림 정도는 움직임이 아니다
        windows.frame = CGRect(x: 10, y: 30, width: 800, height: 600)
        #expect(useCase.isMovingHeldWindow(into: .bottomRight, of: primary))
        // 크기 조절은 옮기기가 아니다 — 끄는 쪽의 맞은편 가장자리가 제자리에 남는다
        windows.frame = CGRect(x: 300, y: 300, width: 640, height: 600)    // 오른쪽 가장자리
        #expect(!useCase.isMovingHeldWindow(into: .bottomRight, of: primary))
        windows.frame = CGRect(x: 100, y: 120, width: 1000, height: 780)   // 왼쪽 위 모서리
        #expect(!useCase.isMovingHeldWindow(into: .bottomRight, of: primary))
        windows.frame = CGRect(x: 500, y: 300, width: 600, height: 600)    // 왼쪽 가장자리
        #expect(!useCase.isMovingHeldWindow(into: .bottomRight, of: primary))
        useCase.dragEnded()
        #expect(useCase.heldWindow == nil)
    }

    /// 메뉴 막대에 붙은 창은 더 올라가지 못한다. 제목 막대를 잡고 위쪽 모서리로 올리면 창이 그대로여도
    /// 옮기는 중이다 — 같은 자리에서 마우스를 어떻게 대느냐에 따라 펼쳐지다 말다 하던 것.
    @Test
    func aWindowAgainstTheTopDraggedIntoATopCornerCountsAsMoving() {
        let atTop = CGRect(x: 0, y: 25, width: 470, height: 480)            // 메뉴 막대(작업 영역 y 25)에 붙은 창
        let (useCase, _) = makeUseCase(window: atTop)
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 200, y: 40), pointer: CGPoint(x: 200, y: 40)))              // 제목 막대
        #expect(useCase.isMovingHeldWindow(into: .topLeft, of: primary))
        #expect(useCase.isMovingHeldWindow(into: .topRight, of: primary))
        #expect(!useCase.isMovingHeldWindow(into: .bottomLeft, of: primary)) // 아래로는 막히지 않는다
    }

    /// 그 밖에는 창이 그대로면 옮기기가 아니다 — 본문에서 시작한 끌기, 가장자리를 잡은 크기 조절,
    /// 메뉴 막대에 붙지 않은 창.
    @Test
    func aWindowThatStaysPutOtherwiseIsNotMoving() {
        let atTop = CGRect(x: 0, y: 25, width: 470, height: 480)
        var (useCase, _) = makeUseCase(window: atTop)
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 200, y: 300), pointer: CGPoint(x: 200, y: 300)))             // 본문 — 글자 고르기
        #expect(!useCase.isMovingHeldWindow(into: .topLeft, of: primary))
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 200, y: 27), pointer: CGPoint(x: 200, y: 27)))              // 위 가장자리 — 크기 조절
        #expect(!useCase.isMovingHeldWindow(into: .topLeft, of: primary))
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 2, y: 40), pointer: CGPoint(x: 2, y: 40)))                // 왼쪽 가장자리
        #expect(!useCase.isMovingHeldWindow(into: .topLeft, of: primary))
        (useCase, _) = makeUseCase(window: CGRect(x: 0, y: 100, width: 470, height: 480))
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 200, y: 115), pointer: CGPoint(x: 200, y: 115)))             // 메뉴 막대에서 떨어진 창
        #expect(!useCase.isMovingHeldWindow(into: .topLeft, of: primary))
    }

    /// macOS 가 배치한 창은 끌기 시작하자마자 원래 크기로 돌아간다. 크기가 바뀌었어도 창이
    /// 통째로 다른 곳에 가 있으면 옮기기다 — 배치해 둔 창을 다시 모서리로 끄는 경우.
    @Test
    func aTiledWindowGivenItsSizeBackStillCountsAsMoving() {
        let tiled = CGRect(x: 0, y: 25, width: 960, height: 1055)          // 왼쪽 절반에 배치된 창
        let (useCase, windows) = makeUseCase(window: tiled)
        #expect(useCase.dragBegan(pressedAt: CGPoint(x: 480, y: 40), pointer: CGPoint(x: 480, y: 40)))
        windows.frame = CGRect(x: 1400, y: 25, width: 800, height: 600)    // 원래 크기로 오른쪽 위 모서리까지
        #expect(useCase.isMovingHeldWindow(into: .topRight, of: primary))
        windows.frame = CGRect(x: -300, y: 25, width: 800, height: 600)    // 왼쪽 위 모서리, 화면 밖으로 걸친 채
        #expect(useCase.isMovingHeldWindow(into: .topLeft, of: primary))
    }

    /// 자리는 그 자리의 격자와 설정 ▸ 여백으로 계산한다.
    @Test
    func aPlaceGoesToItsAreaWithTheMargins() {
        let store = FakeSettings()
        let (useCase, windows) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), store: store)
        useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 400, y: 310))
        let window = try! #require(useCase.heldWindow)
        let bottomRight = CornerPaletteItem(id: UUID(), grid: Self.twoByTwo, area: area(1, 1, 1, 1))
        #expect(useCase.place(window, at: bottomRight, on: primary).outcome
                == .placed(CGRect(x: 960, y: 553, width: 960, height: 527)))
        #expect(windows.frame == CGRect(x: 960, y: 553, width: 960, height: 527))
    }

    /// 설정 ▸ 여백에서 켠 여백을 모든 배치처럼 지킨다.
    @Test
    func aPlaceKeepsTheMarginsSwitchedOnInSettings() {
        let store = FakeSettings()
        let (useCase, windows) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), store: store)
        useCase.dragBegan(pressedAt: CGPoint(x: 400, y: 310), pointer: CGPoint(x: 400, y: 310))
        let window = try! #require(useCase.heldWindow)
        store.set(true, for: .edgeMarginsEnabled)
        let leftThird = CornerPaletteItem(id: UUID(), grid: GridSize(columns: 3, rows: 1), area: area(0, 0, 1, 1))
        #expect(useCase.frame(for: leftThird, on: primary) == CGRect(x: 10, y: 35, width: 633, height: 1035))
        _ = useCase.place(window, at: leftThird, on: primary)
        #expect(windows.frame == CGRect(x: 10, y: 35, width: 633, height: 1035))
    }

    // MARK: - 설정과 마우스

    /// 자리가 펼칠 것 — 저장된 목록, 없으면 처음 목록. macOS 가 거기서 주는 것뿐이면 열리지 않는다.
    @Test
    func whatASpotOffersComesFromSettings() {
        let places = FakeCornerPlaces()
        let (useCase, _) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), places: places)
        let opened = try! #require(useCase.places(openingAt: .topLeft))
        #expect(opened.map(\.grid) == ScreenSpot.topLeft.defaultItems().map(\.grid))
        #expect(opened.map(\.area) == ScreenSpot.topLeft.defaultItems().map(\.area))
        places.kept[.topLeft] = [ScreenSpot.topLeft.systemTile(id: UUID())]
        #expect(useCase.places(openingAt: .topLeft) == nil)
        places.kept[.topLeft] = []
        #expect(useCase.places(openingAt: .topLeft) == nil)
    }

    /// 마우스는 보기만 하고 넘겨준다. 스위치와 그 변화는 설정에서 온다.
    @Test
    func theDragComesThroughTheUseCase() {
        let store = FakeSettings(), mouse = FakeMouse()
        let (useCase, _) = makeUseCase(window: CGRect(x: 300, y: 300, width: 800, height: 600), store: store,
                                       mouse: mouse)
        var events: [MouseButtonEvent] = []
        useCase.watchMouse { events.append($0) }
        mouse.send(.pressed)
        mouse.send(.released)
        useCase.stopWatchingMouse()
        mouse.send(.pressed)
        #expect(events == [.pressed, .released])

        #expect(useCase.isEnabled)
        var heard = 0
        let watch = useCase.watchSettings { heard += 1 }
        store.set(false, for: .cornerPaletteEnabled)
        #expect(!useCase.isEnabled)
        #expect(heard == 1)
        watch.cancel()
        store.set(true, for: .cornerPaletteEnabled)
        #expect(heard == 1)
    }
}
