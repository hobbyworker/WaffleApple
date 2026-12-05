import AppKit
import Domain
import Testing
import DataLayer

/// AppKit(아래-왼쪽 원점, y 위로)의 화면을 창 좌표(위-왼쪽 원점, y 아래로)로 — 주 화면의 위가 0 이고, 모든 화면과
/// 그 작업 영역이 주 화면의 높이로 같이 뒤집힌다. 이 Mac 의 화면으로 본다.
@MainActor
struct ScreenSpaceTests {
    @Test
    func screensAreTurnedTopLeft() throws {
        let appKit = NSScreen.screens
        let height = try #require(appKit.first).frame.maxY
        func flipped(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
        }
        let screens = NSScreenRepository().screens()
        #expect(screens.count == appKit.count)
        #expect(screens.first?.frame.minY == 0)
        for (screen, original) in zip(screens, appKit) {
            #expect(screen.frame == flipped(original.frame))
            #expect(screen.workArea == flipped(original.visibleFrame))
        }
    }
}
