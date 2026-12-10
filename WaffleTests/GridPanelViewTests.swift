import AppKit
import Presentation
import SwiftUI
import Testing
@testable import Waffle

/// 격자 패널의 열·행 조절은 접혀 있다가 손잡이로 펼친다. 창 크기를 다시 잡는
/// `fitPanelToContent` 가 쓰므로, 모델을 바꾼 **그 자리에서** `fittingSize` 가 새 내용을 알아야 한다.
struct GridPanelViewTests {
    private func hosting(_ model: GridPanelModel) -> NSHostingView<GridPanelView> {
        NSHostingView(rootView: GridPanelView(model: model, actions: .init(
            dragStarted: {}, selectionChanged: { _ in }, commit: { _ in }, gridChanged: { _ in },
            toggleGridControls: {}, keepsPanelOpenChanged: { _ in },
            showsResizePreviewChanged: { _ in }, openSettings: {}, close: {}, closeNotice: {},
            openPane: { _ in }), extraFeature: nil))
    }

    @Test
    func unfoldingTheControlsMakesTheContentTallerAtOnce() {
        let model = GridPanelModel()
        model.workArea = CGSize(width: 3008, height: 1662)
        let view = hosting(model)
        view.layoutSubtreeIfNeeded()
        let folded = view.fittingSize

        model.showsGridControls = true
        view.layoutSubtreeIfNeeded()
        let unfolded = view.fittingSize
        #expect(unfolded.height > folded.height + 10)

        model.showsGridControls = false
        view.layoutSubtreeIfNeeded()
        #expect(view.fittingSize.height == folded.height)
    }

    /// "이 격자로 시작" 안내문은 격자 너비로 줄바꿈되어야 한다 — 아니면 패널이 넓어지거나 글이 잘린다.
    @Test
    func theFixedGridNoteWrapsInsteadOfWideningThePanel() {
        let model = GridPanelModel()
        model.workArea = CGSize(width: 3008, height: 1662)
        model.showsGridControls = true
        let view = hosting(model)
        view.layoutSubtreeIfNeeded()
        let free = view.fittingSize

        model.gridIsFixed = true
        view.layoutSubtreeIfNeeded()
        let fixed = view.fittingSize
        #expect(fixed.height > free.height)
        #expect(fixed.width <= free.width + 0.5)
    }

    /// 펼친 조절기에는 열·행 말고 패널 스위치 둘도 있다 — 안내문이 붙어도 너비는 그대로다.
    @Test
    func thePanelSwitchesRideAlongWithTheColumnsAndRows() {
        let model = GridPanelModel()
        model.workArea = CGSize(width: 3008, height: 1662)
        let view = hosting(model)
        view.layoutSubtreeIfNeeded()
        let folded = view.fittingSize

        model.showsGridControls = true
        view.layoutSubtreeIfNeeded()
        let unfolded = view.fittingSize
        // 열·행 두 줄 + 구분선 + 체크박스 두 줄
        #expect(unfolded.height > folded.height + 60)
        #expect(unfolded.width <= folded.width + 0.5)
    }

    /// 톱니는 손잡이와 같은 줄에 겹쳐 놓았다 — 옆에 세우면 손잡이가 가운데에서 밀린다.
    /// 그래서 톱니가 생겨도 그 줄의 **높이도 패널 너비도** 달라지지 않아야 하고, 접으면
    /// 원래 크기로 정확히 돌아와야 한다. (오른쪽 끝이 ✕ 와 같은 세로선인지는 눈으로 본다.)
    @Test
    func theGearRidesTheHandleRowWithoutMovingIt() {
        let model = GridPanelModel()
        model.workArea = CGSize(width: 3008, height: 1662)
        let view = hosting(model)
        view.layoutSubtreeIfNeeded()
        let folded = view.fittingSize

        model.showsGridControls = true
        view.layoutSubtreeIfNeeded()
        #expect(view.fittingSize.width <= folded.width + 0.5)

        model.showsGridControls = false
        view.layoutSubtreeIfNeeded()
        #expect(view.fittingSize == folded)
    }
}
