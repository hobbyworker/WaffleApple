import CoreGraphics
import Testing
import Domain
import PortFakes

/// 창이 어느 화면에 있는지, 다음 화면이 어디인지, 좌표를 어떻게 뒤집는지.
struct ScreenArrangementTests {
    /// 왼쪽 1440×900 (x 음수), 가운데 주 화면 1920×1080, 오른쪽 위로 올라간 1080×1920.
    static let left = SampleScreens.left
    static let primary = SampleScreens.primary
    static let right = SampleScreens.right
    private let all = [primary, right, left]

    @Test
    func aStraddlingWindowBelongsToTheScreenShowingMoreOfIt() {
        let window = CGRect(x: 1700, y: 100, width: 600, height: 400)   // 220 on primary, 380 on right
        #expect(ScreenArrangement.screen(containing: window, among: all)?.id == 3)
    }

    @Test
    func anOffScreenWindowBelongsToTheNearestScreen() {
        let window = CGRect(x: 500, y: 3000, width: 300, height: 200)
        #expect(ScreenArrangement.screen(containing: window, among: all)?.id == 1)
    }

    @Test
    func nextScreenGoesLeftToRightAndWraps() {
        #expect(ScreenArrangement.ordered(all).map(\.id) == [2, 1, 3])
        #expect(ScreenArrangement.screen(after: 2, among: all)?.id == 1)
        #expect(ScreenArrangement.screen(after: 1, among: all)?.id == 3)
        #expect(ScreenArrangement.screen(after: 3, among: all)?.id == 2)
        #expect(ScreenArrangement.screen(after: 99, among: all) == nil)
        #expect(ScreenArrangement.screen(after: 1, among: [Self.primary])?.id == 1)
    }

    @Test
    func thePointerPicksTheScreenUnderIt() {
        #expect(ScreenArrangement.screen(containing: CGPoint(x: -10, y: 500), among: all)?.id == 2)
        #expect(ScreenArrangement.screen(containing: CGPoint(x: 2500, y: -300), among: all)?.id == 3)
    }

    /// AppKit 은 주 화면의 왼쪽 아래에서 위로 센다 — 한 번 뒤집으면 다른 쪽이고, 두 번이면 그대로다. 주 화면보다 위로 올라간 화면은
    /// 창 좌표의 y 가 음수다.
    @Test
    func aFrameAndAPointFlipBetweenWindowSpaceAndAppKitSpace() {
        let frame = CGRect(x: 10, y: 40, width: 1489, height: 1642)
        #expect(ScreenSpace.flipped(frame, primaryHeight: 1692) == CGRect(x: 10, y: 10, width: 1489, height: 1642))
        #expect(ScreenSpace.flipped(ScreenSpace.flipped(frame, primaryHeight: 1692), primaryHeight: 1692) == frame)
        #expect(ScreenSpace.flipped(CGRect(x: 3008, y: -471, width: 2048, height: 2304), primaryHeight: 1692)
                == CGRect(x: 3008, y: -141, width: 2048, height: 2304))
        #expect(ScreenSpace.flipped(CGPoint(x: 5, y: 30), primaryHeight: 1692) == CGPoint(x: 5, y: 1662))
    }
}
