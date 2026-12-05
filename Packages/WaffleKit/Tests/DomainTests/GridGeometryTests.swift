import CoreGraphics
import Testing
import Domain

/// 칸 → 창 프레임. 모든 배치(패널, 미리보기, 배치 단축키)가 이 계산 하나를 지나간다.
struct GridGeometryTests {
    /// 1920×1080 화면, 위에 25pt 메뉴바.
    private let visible = CGRect(x: 0, y: 25, width: 1920, height: 1055)

    @Test
    func halvesSplitTheScreenExactly() {
        let grid = GridSize(columns: 2, rows: 1)
        let left = GridGeometry.frame(for: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1),
                                      in: grid, on: visible, margins: .none)
        let right = GridGeometry.frame(for: GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1),
                                       in: grid, on: visible, margins: .none)
        #expect(left == CGRect(x: 0, y: 25, width: 960, height: 1055))
        #expect(right == CGRect(x: 960, y: 25, width: 960, height: 1055))
    }

    /// 1000pt 를 셋으로 나누면 333.33… — 경계를 제각각 반올림하면 1pt 이음매나 겹침이 생긴다.
    @Test
    func thirdsTileWithoutASeam() {
        let screen = CGRect(x: 0, y: 0, width: 1000, height: 600)
        let grid = GridSize(columns: 3, rows: 1)
        let frames = (0..<3).map {
            GridGeometry.frame(for: GridArea(column: $0, row: 0, columnSpan: 1, rowSpan: 1),
                               in: grid, on: screen, margins: .none)
        }
        #expect(frames[0].minX == 0)
        #expect(frames[0].maxX == frames[1].minX)
        #expect(frames[1].maxX == frames[2].minX)
        #expect(frames[2].maxX == 1000)
        #expect(frames.allSatisfy { $0.width == $0.width.rounded() })
    }

    @Test
    func marginsKeepEdgesAndGapsExact() {
        let screen = CGRect(x: 0, y: 0, width: 1000, height: 500)
        let margins = GridMargins(top: 10, left: 10, bottom: 10, right: 10, horizontalGap: 10, verticalGap: 10)
        let grid = GridSize(columns: 2, rows: 2)
        let topLeft = GridGeometry.frame(for: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1),
                                         in: grid, on: screen, margins: margins)
        let topRight = GridGeometry.frame(for: GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1),
                                          in: grid, on: screen, margins: margins)
        let bottomLeft = GridGeometry.frame(for: GridArea(column: 0, row: 1, columnSpan: 1, rowSpan: 1),
                                            in: grid, on: screen, margins: margins)
        #expect(topLeft == CGRect(x: 10, y: 10, width: 485, height: 235))
        #expect(topRight.minX - topLeft.maxX == 10)
        #expect(bottomLeft.minY - topLeft.maxY == 10)
        #expect(topRight.maxX == 990)
        #expect(bottomLeft.maxY == 490)
    }

    /// 여러 칸에 걸친 영역은 그 안의 간격까지 삼킨다 — 전체 영역은 여백을 뺀 화면 전부다.
    @Test
    func everythingFillsTheUsableArea() {
        let margins = GridMargins(top: 8, left: 12, bottom: 16, right: 20, horizontalGap: 6, verticalGap: 6)
        let grid = GridSize(columns: 6, rows: 4)
        let frame = GridGeometry.frame(for: grid.everything, in: grid, on: visible, margins: margins)
        #expect(frame == CGRect(x: 12, y: 33, width: 1920 - 12 - 20, height: 1055 - 8 - 16))
    }

    /// 주 화면 왼쪽 화면은 x 가 음수다 — 반올림이 부호에 따라 달라지면 거기서만 이음매가 생긴다.
    @Test
    func aScreenLeftOfThePrimaryTilesTheSame() {
        let grid = GridSize(columns: 3, rows: 2)
        let primary = CGRect(x: 0, y: 0, width: 1000, height: 700)
        let leftOfIt = primary.offsetBy(dx: -1440, dy: 0)
        for column in 0..<3 {
            let area = GridArea(column: column, row: 1, columnSpan: 1, rowSpan: 1)
            let a = GridGeometry.frame(for: area, in: grid, on: primary, margins: .none)
            let b = GridGeometry.frame(for: area, in: grid, on: leftOfIt, margins: .none)
            #expect(b == a.offsetBy(dx: -1440, dy: 0))
        }
    }
}

struct GridAreaTests {
    @Test
    func spanningIgnoresDragDirection() {
        let a = GridCell(column: 4, row: 3), b = GridCell(column: 1, row: 0)
        #expect(GridArea.spanning(a, b) == GridArea(column: 1, row: 0, columnSpan: 4, rowSpan: 4))
        #expect(GridArea.spanning(b, a) == GridArea.spanning(a, b))
        #expect(GridArea.spanning(a, a) == GridArea(column: 4, row: 3, columnSpan: 1, rowSpan: 1))
    }

    @Test
    func containsIsHalfOpen() {
        let area = GridArea(column: 1, row: 1, columnSpan: 2, rowSpan: 1)
        #expect(area.contains(GridCell(column: 1, row: 1)))
        #expect(area.contains(GridCell(column: 2, row: 1)))
        #expect(!area.contains(GridCell(column: 3, row: 1)))
        #expect(!area.contains(GridCell(column: 1, row: 2)))
    }

    @Test
    func clampingToASmallerGridKeepsWhatFits() {
        let area = GridArea(column: 4, row: 2, columnSpan: 4, rowSpan: 4)
        #expect(area.clamped(to: GridSize(columns: 6, rows: 4))
                == GridArea(column: 4, row: 2, columnSpan: 2, rowSpan: 2))
        #expect(area.clamped(to: GridSize(columns: 3, rows: 3)) == nil)
    }

    @Test
    func gridSizeIsClamped() {
        #expect(GridSize(columns: 0, rows: 99) == GridSize(columns: 1, rows: GridSize.range.upperBound))
    }

    /// 한계는 12 — 2·3·4·6 으로 나뉘어 절반 · 3분의 1 · 4분의 1 · 6분의 1 이 다 나온다.
    @Test
    func theLimitIsTwelveAndSplitsEvenly() {
        #expect(GridSize.range == 1...12)
        #expect([2, 3, 4, 6].allSatisfy { GridSize.range.upperBound % $0 == 0 })
        #expect(GridSize(columns: 20, rows: 16) == GridSize(columns: 12, rows: 12))
    }

    // MARK: - The cell a point is in

    /// 점이 든 칸은 창을 놓는 셈 그대로다 — 칸 사이 틈의 점은 앞 칸의 것, 바깥의 점은 가까운 가장자리
    /// 칸의 것. 작업 영역이 화면 어디에 있든 같다.
    @Test
    func aPointBelongsToTheCellItIsInAndAGapToTheCellBefore() {
        let workArea = CGRect(x: -1440, y: 180, width: 1440, height: 900)   // 주 화면 왼쪽
        let margins = GridMargins(top: 10, left: 10, bottom: 10, right: 10, horizontalGap: 20, verticalGap: 20)
        let grid = GridSize(columns: 3, rows: 2)
        func cell(_ x: CGFloat, _ y: CGFloat) -> GridCell {
            GridGeometry.cell(at: CGPoint(x: x, y: y), in: grid, on: workArea, margins: margins)
        }
        // Every cell's own frame picks it, at its centre.
        for column in 0..<3 {
            for row in 0..<2 {
                let frame = GridGeometry.frame(for: GridArea(column: column, row: row, columnSpan: 1, rowSpan: 1),
                                               in: grid, on: workArea, margins: margins)
                #expect(cell(frame.midX, frame.midY) == GridCell(column: column, row: row))
            }
        }
        let first = GridGeometry.frame(for: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1), in: grid,
                                       on: workArea, margins: margins)
        #expect(cell(first.maxX + 10, first.midY) == GridCell(column: 0, row: 0))   // the gap after it
        #expect(cell(-5000, -5000) == GridCell(column: 0, row: 0))
        #expect(cell(5000, 5000) == GridCell(column: 2, row: 1))
    }
}
