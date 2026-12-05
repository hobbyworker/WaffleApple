import CoreGraphics
import Domain
import PortFakes
import Testing
@testable import Presentation

/// 모서리 팔레트의 타일 — 어디에 놓이고, 포인터가 어느 타일 위에 있는지.
@MainActor
struct CornerPaletteLayoutTests {
    private let primary = SampleScreens.primary   // 1920×1080, 작업 영역 y 25…1080

    @Test
    func tilesRunFromTheCornerAlongItsSideEdge() {
        let work = primary.workArea
        let top = CornerPaletteLayout.tileFrames(count: 4, at: .topLeft, pointer: .zero, in: work)
        #expect(top.first?.minX == work.minX + CornerPaletteLayout.inset)
        #expect(top.first?.minY == work.minY + CornerPaletteLayout.inset)
        #expect(zip(top, top.dropFirst()).allSatisfy { $0.maxY < $1.minY })

        let bottom = CornerPaletteLayout.tileFrames(count: 4, at: .bottomRight, pointer: .zero, in: work)
        #expect(bottom.first?.maxX == work.maxX - CornerPaletteLayout.inset)
        #expect(bottom.first?.maxY == work.maxY - CornerPaletteLayout.inset)
        #expect(zip(bottom, bottom.dropFirst()).allSatisfy { $0.minY > $1.maxY })
    }

    @Test
    func tilesShrinkToFitAShortWorkArea() {
        let short = CGRect(x: 0, y: 25, width: 1280, height: 500)
        let tiles = CornerPaletteLayout.tileFrames(count: 9, at: .topLeft, pointer: .zero, in: short)
        #expect(tiles.count == 9)
        #expect(tiles.last!.maxY <= short.maxY)
    }

    /// 타일 사이 · 타일과 화면 가장자리 사이도 그 타일이다. 가장자리 바로 위는 macOS 의 몫이다.
    @Test
    func theTileUnderThePointerIsForgivingExceptAtTheEdge() {
        let screen = primary.frame
        let tiles = CornerPaletteLayout.tileFrames(count: 4, at: .topLeft, pointer: .zero, in: primary.workArea)
        func tile(_ x: CGFloat, _ y: CGFloat) -> Int? {
            CornerPaletteLayout.tile(at: CGPoint(x: x, y: y), among: tiles, spot: .topLeft, screen: screen)
        }
        #expect(tile(tiles[1].midX, tiles[1].midY) == 1)
        #expect(tile(8, tiles[2].midY) == 2)                                    // 타일 왼쪽의 빈 곳
        #expect(tile(tiles[0].midX, tiles[0].maxY + CornerPaletteLayout.spacing / 2 - 1) == 0)
        #expect(tile(1, tiles[2].midY) == nil)                                  // 화면 가장자리
        #expect(tile(10, 10) == nil)                                            // 모서리 그 자체
        #expect(tile(tiles[0].maxX + CornerPaletteLayout.inset + 5, tiles[0].midY) == nil)
    }

    /// 왼쪽 · 오른쪽 가장자리에서는 포인터 높이를 가운데로 세로로, 위에서는 포인터를 가운데로 가로로
    /// 펼쳐진다. 작업 영역 밖으로 나가지 않는다.
    @Test
    func atAnEdgeTheTilesCentreOnThePointer() {
        let work = primary.workArea
        let inset = CornerPaletteLayout.inset
        let left = CornerPaletteLayout.tileFrames(count: 3, at: .left, pointer: CGPoint(x: 1, y: 540), in: work)
        #expect(left.allSatisfy { $0.minX == work.minX + inset })
        #expect(abs((left.first!.minY + left.last!.maxY) / 2 - 540) < 1)
        let nearTop = CornerPaletteLayout.tileFrames(count: 3, at: .right, pointer: CGPoint(x: 1919, y: 40), in: work)
        #expect(nearTop.allSatisfy { $0.maxX == work.maxX - inset })
        #expect(nearTop.first!.minY == work.minY + inset)                       // 위로 밀려 나가지 않는다

        let top = CornerPaletteLayout.tileFrames(count: 2, at: .top, pointer: CGPoint(x: 960, y: 0), in: work)
        #expect(top.allSatisfy { $0.minY == work.minY + inset })
        #expect(abs((top.first!.minX + top.last!.maxX) / 2 - 960) < 1)
        #expect(zip(top, top.dropFirst()).allSatisfy { $0.maxX < $1.minX })
        let nearRight = CornerPaletteLayout.tileFrames(count: 2, at: .top, pointer: CGPoint(x: 1900, y: 0), in: work)
        #expect(nearRight.last!.maxX == work.maxX - inset)
    }

    /// 위 가장자리의 타일은 화면 위끝까지와 사이 틈의 절반까지 제 것이다. 가장자리 바로 위는 macOS 의 몫이다.
    @Test
    func aTopTileReachesUpToTheScreenEdge() {
        let tiles = CornerPaletteLayout.tileFrames(count: 2, at: .top, pointer: CGPoint(x: 960, y: 0), in: primary.workArea)
        func tile(_ x: CGFloat, _ y: CGFloat) -> Int? {
            CornerPaletteLayout.tile(at: CGPoint(x: x, y: y), among: tiles, spot: .top, screen: primary.frame)
        }
        #expect(tile(tiles[0].midX, tiles[0].midY) == 0)
        #expect(tile(tiles[1].midX, 10) == 1)                                    // 타일 위의 빈 곳
        #expect(tile(tiles[0].maxX + CornerPaletteLayout.spacing / 2 - 1, tiles[0].midY) == 0)
        #expect(tile(tiles[1].midX, 1) == nil)                                    // 화면 가장자리
        #expect(tile(tiles[1].maxX + 40, tiles[1].midY) == nil)
    }
}
