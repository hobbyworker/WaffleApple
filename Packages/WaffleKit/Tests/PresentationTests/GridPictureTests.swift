import CoreGraphics
import Testing
import Domain
import Presentation

/// 패널의 격자는 배치의 축소판이다 — 칸은 창이 놓일 자리에, 여백과 간격은 같은 비율로 줄어든다.
@MainActor
struct GridPictureTests {
    private let grid = GridDimensions(columns: 6, rows: 4)
    /// 가로가 긴 4K 작업 영역과, 그것을 360pt 너비로 그린 패널의 격자.
    private let workArea = CGSize(width: 3008, height: 1662)
    private let view = CGSize(width: 360, height: 199)

    private func close(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }

    @Test
    func withoutMarginsTheCellsMeetEdgeToEdge() {
        let picture = GridPicture(grid: grid, viewSize: view, workArea: workArea, margins: .none)
        let first = picture.rect(column: 0, row: 0)
        let last = picture.rect(column: 5, row: 3)
        #expect(first.origin == .zero)
        #expect(close(last.maxX, view.width) && close(last.maxY, view.height))
        for column in 0..<5 {
            let left = picture.rect(column: column, row: 0)
            let right = picture.rect(column: column + 1, row: 0)
            #expect(close(left.maxX, right.minX))
        }
    }

    @Test
    func marginsShowAtTheScreensScale() {
        let picture = GridPicture(grid: grid, viewSize: view, workArea: workArea,
                                  margins: panelMargins(edges: 40, gaps: 20))
        let scale = view.width / workArea.width
        let first = picture.rect(column: 0, row: 0)
        let second = picture.rect(column: 1, row: 0)
        #expect(close(first.minX, 40 * scale))
        #expect(abs((second.minX - first.maxX) - 20 * scale) < 1 * scale)   // edges snap to whole screen points
    }

    @Test
    func anAreaIsOnePieceAndIsTheWindowsFrameScaledDown() {
        let picture = GridPicture(grid: grid, viewSize: view, workArea: workArea, margins: panelMargins(edges: 8, gaps: 8))
        let margins = GridMargins(top: 8, left: 8, bottom: 8, right: 8, horizontalGap: 8, verticalGap: 8)
        let frame = GridGeometry.frame(for: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4),
                                       in: GridSize(columns: 6, rows: 4), on: CGRect(origin: .zero, size: workArea),
                                       margins: margins)
        let rect = picture.rect(of: CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4))
        #expect(close(rect.minX, frame.minX * view.width / workArea.width))
        #expect(close(rect.width, frame.width * view.width / workArea.width))
        #expect(close(rect.height, frame.height * view.height / workArea.height))
    }

    @Test
    func whatYouSeeIsWhatYouPick() {
        let picture = GridPicture(grid: grid, viewSize: view, workArea: workArea, margins: panelMargins(edges: 60, gaps: 30))
        /// The one cell a click at `point` picks.
        func cell(at point: CGPoint) -> CellArea { picture.area(from: point, to: point) }
        func cell(_ column: Int, _ row: Int) -> CellArea { CellArea(column: column, row: row, columnSpan: 1, rowSpan: 1) }
        for row in 0..<4 {
            for column in 0..<6 {
                let rect = picture.rect(column: column, row: row)
                #expect(cell(at: CGPoint(x: rect.midX, y: rect.midY)) == cell(column, row))
            }
        }
        // In the edge margin, or past the view: the nearest edge cell.
        #expect(cell(at: CGPoint(x: 1, y: 1)) == cell(0, 0))
        #expect(cell(at: CGPoint(x: 999, y: 999)) == cell(5, 3))
        // In a gap: the cell before it.
        let left = picture.rect(column: 2, row: 1)
        #expect(cell(at: CGPoint(x: left.maxX + 0.5, y: left.midY)) == cell(2, 1))
    }

    @Test
    func aGridForNoParticularScreenIgnoresMargins() {
        let picture = GridPicture(grid: grid, viewSize: CGSize(width: 360, height: 240), workArea: nil,
                                  margins: panelMargins(edges: 40, gaps: 20))
        #expect(picture.rect(column: 0, row: 0) == CGRect(x: 0, y: 0, width: 60, height: 60))
    }
}
