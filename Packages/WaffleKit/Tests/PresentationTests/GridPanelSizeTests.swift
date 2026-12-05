import CoreGraphics
import Testing
import Presentation

/// 패널의 격자는 작업 영역의 **비율**만 갖고 **크기**는 갖지 않는다 — 긴 쪽이 늘 `gridLength`.
@MainActor
struct GridPanelSizeTests {
    @Test
    func landscapeFitsTheWidth() {
        // 가로가 긴 4K 작업 영역 3008×1662
        let size = GridPanelModel.gridSize(forAspect: 1662.0 / 3008.0)
        #expect(size == CGSize(width: 360, height: 199))
    }

    @Test
    func portraitFitsTheHeight() {
        // 세로로 긴 작업 영역 2048×2304
        let size = GridPanelModel.gridSize(forAspect: 2304.0 / 2048.0)
        #expect(size == CGSize(width: 320, height: 360))
    }

    @Test
    func extremeRatiosAreNotClamped() {
        #expect(GridPanelModel.gridSize(forAspect: 1440.0 / 5120.0) == CGSize(width: 360, height: 101))  // 32:9
        #expect(GridPanelModel.gridSize(forAspect: 16.0 / 9.0) == CGSize(width: 203, height: 360))       // 세로 16:9
        #expect(GridPanelModel.gridSize(forAspect: 1) == CGSize(width: 360, height: 360))
    }

    @Test
    func theShapeIsTheScreensWithinRounding() {
        for aspect in [0.3, 0.5625, 0.625, 0.8889, 1.0, 1.125, 1.6, 2.4] as [CGFloat] {
            let size = GridPanelModel.gridSize(forAspect: aspect)
            #expect(max(size.width, size.height) == GridPanelModel.gridLength)
            #expect(abs(size.height / size.width - aspect) < 0.01 * max(aspect, 1))
        }
    }

    @Test
    func aBrokenAspectStillGivesAGrid() {
        #expect(GridPanelModel.gridSize(forAspect: 0) == CGSize(width: 360, height: 360))
        #expect(GridPanelModel.gridSize(forAspect: .nan) == CGSize(width: 360, height: 360))
    }

    /// 화면은 제 창을 AppKit 의 자리로 놓는다 — 창 좌표의 자리를 주 화면의 높이로 뒤집은 것.
    @Test
    func thePanelIsPlacedInAppKitSpace() {
        #expect(AppKitFrame.of(CGRect(x: 924, y: 465, width: 392, height: 270), primaryHeight: 1260)
                == CGRect(x: 924, y: 525, width: 392, height: 270))
    }
}
