import AppKit
import Domain
import Testing
@testable import DataLayer

/// 앱 아이콘은 Domain 이 간직하는 꼴의 픽셀로 그린다 — RGBA, 미리 곱한 알파, sRGB, 맨 윗줄부터.
@MainActor
struct AppIconTests {
    @Test
    func anImageIsDrawnIntoPixelsOfTheSizeAskedFor() throws {
        let red = NSImage(size: NSSize(width: 64, height: 64), flipped: false) { rect in
            NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1).setFill()
            rect.fill()
            return true
        }
        let icon = try #require(AXWindowRepository.pixels(of: red, side: 4))
        #expect(icon.width == 4)
        #expect(icon.height == 4)
        #expect(icon.pixels.count == 4 * 4 * 4)
        #expect(Array(icon.pixels.prefix(4)) == [255, 0, 0, 255])
    }

    /// 반쯤 비치는 아이콘은 알파를 미리 곱한 값으로 — 화면이 그대로 얹을 수 있게.
    @Test
    func seeThroughPartsArePremultiplied() throws {
        let halfRed = NSImage(size: NSSize(width: 8, height: 8), flipped: false) { rect in
            NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 0.5).setFill()
            rect.fill(using: .copy)
            return true
        }
        let icon = try #require(AXWindowRepository.pixels(of: halfRed, side: 2))
        let alpha = Int(icon.pixels[3])
        #expect(abs(alpha - 128) <= 1)
        #expect(abs(Int(icon.pixels[0]) - alpha) <= 1)
    }
}
