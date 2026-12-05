import AppKit
import Observation
import Presentation
import SwiftUI
import Testing
@testable import Waffle

/// 칸을 끌어 고르기 — 끌기마다 한 번 시작을 알리고, 걸음과 놓기를 그대로 건넨다(Esc 로 버린 끌기를 무시하는 것은
/// 패널의 컨트롤러다). 제 창에 `NSEvent` 를 직접 보내 드래그를 흉내 내므로, 실제 포인터도 다른 앱의 창도 건드리지 않는다.
struct GridSelectionDragTests {
    @Observable
    final class Harness {
        var selection: CellArea?
        var starts = 0
        var committed: [CellArea] = []
    }

    struct HarnessView: View {
        @Bindable var harness: Harness
        var body: some View {
            GridSelectionView(grid: GridDimensions(columns: 6, rows: 4), selection: $harness.selection,
                              onDragStart: { harness.starts += 1 },
                              onCommit: { harness.committed.append($0) })
        }
    }

    private let size = CGSize(width: 360, height: 240)
    private let harness = Harness()
    private let window: NSWindow

    init() {
        window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: [.borderless],
                          backing: .buffered, defer: false)
        window.contentView = NSHostingView(rootView: HarnessView(harness: harness))
        // On screen for AppKit, nowhere the user can see it; borderless, so it never takes key.
        window.setFrameOrigin(CGPoint(x: -20_000, y: -20_000))
        window.orderFrontRegardless()
        window.contentView?.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }

    private func finish() {
        window.orderOut(nil)
    }

    /// The centre of a cell, in window coordinates (origin bottom-left).
    private func point(_ column: Int, _ row: Int) -> CGPoint {
        let rect = GridPicture(grid: GridDimensions(columns: 6, rows: 4), viewSize: size, workArea: nil,
                               margins: .none).rect(column: column, row: row)
        return CGPoint(x: rect.midX, y: size.height - rect.midY)
    }

    private func send(_ type: NSEvent.EventType, at location: CGPoint) {
        let event = NSEvent.mouseEvent(with: type, location: location, modifierFlags: [],
                                       timestamp: ProcessInfo.processInfo.systemUptime,
                                       windowNumber: window.windowNumber, context: nil,
                                       eventNumber: 0, clickCount: 1, pressure: 1)!
        window.sendEvent(event)
        RunLoop.main.run(until: Date().addingTimeInterval(0.03))
    }

    @Test
    func anOrdinaryDragCommitsItsArea() {
        defer { finish() }
        send(.leftMouseDown, at: point(0, 0))
        send(.leftMouseDragged, at: point(2, 1))
        send(.leftMouseUp, at: point(2, 1))
        #expect(harness.starts == 1)
        #expect(harness.committed == [CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 2)])
    }

    /// 끌기마다 시작을 한 번 — 걸음마다가 아니다. 컨트롤러는 그때 지난 끌기의 취소를 잊는다.
    @Test
    func eachDragStartsOnce() {
        defer { finish() }
        send(.leftMouseDown, at: point(0, 0))
        send(.leftMouseDragged, at: point(1, 1))
        send(.leftMouseDragged, at: point(2, 1))
        send(.leftMouseUp, at: point(2, 1))
        send(.leftMouseDown, at: point(4, 2))
        send(.leftMouseUp, at: point(4, 2))
        #expect(harness.starts == 2)
        #expect(harness.committed == [CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 2),
                                      CellArea(column: 4, row: 2, columnSpan: 1, rowSpan: 1)])
    }
}
