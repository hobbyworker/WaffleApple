import AppKit
import Observation
import Presentation
import SwiftUI
import Testing
@testable import Waffle

/// 오른쪽에서 왼쪽으로 쓰는 언어에서도 화면의 자리를 그린 것은 뒤집히지 않는다 — 격자의 왼쪽 칸은 화면의
/// 왼쪽이고, 팔레트의 타일은 컨트롤러가 셈하는 그 자리에 그려진다. 언어가 아니라 방향으로 본다: macOS 는
/// RTL 언어면 어느 언어든 같은 방향을 넘겨준다. 격자는 제 창에 `NSEvent` 를 직접 보내 누르므로 실제 포인터도
/// 다른 앱의 창도 건드리지 않고, 팔레트는 화면 밖에서 그려 본다.
@MainActor
struct RightToLeftTests {
    // MARK: - 격자

    @Observable
    final class Harness {
        var selection: CellArea?
        var committed: [CellArea] = []
    }

    struct HarnessView: View {
        @Bindable var harness: Harness
        var body: some View {
            GridSelectionView(grid: RightToLeftTests.grid, selection: $harness.selection,
                              onCommit: { harness.committed.append($0) })
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private static let grid = GridDimensions(columns: 6, rows: 4)

    // MARK: - 앱의 방향

    struct DirectionProbe: View {
        let seen: (LayoutDirection) -> Void
        @Environment(\.layoutDirection) private var direction
        var body: some View {
            Color.clear.onAppear { seen(direction) }
        }
    }

    /// 앱의 방향은 앱의 언어를 따른다 — RTL 언어면 창의 단추부터 설정의 사이드바까지 오른쪽에서 왼쪽이 된다.
    /// 앱 안에서 고른 언어가 시스템과 방향이 달라도 그렇다. 다른 언어로는 `xcodebuild test -testLanguage <code>`.
    @Test
    func theAppsDirectionFollowsItsLanguage() {
        let language = Bundle.main.preferredLocalizations.first ?? "en"
        let rightToLeft = Locale.Language(identifier: language).characterDirection == .rightToLeft
        #expect(NSApp.userInterfaceLayoutDirection == (rightToLeft ? .rightToLeft : .leftToRight))

        var seen: LayoutDirection?
        let host = NSHostingView(rootView: DirectionProbe { seen = $0 })
        host.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        #expect(seen == (rightToLeft ? .rightToLeft : .leftToRight), "\(language)")
    }

    /// 왼쪽 위 칸을 누르면 왼쪽 위 칸이 골라진다 — 창은 화면의 왼쪽 위로 간다.
    @Test
    func theGridsLeftCellIsTheScreensLeft() {
        let size = CGSize(width: 360, height: 240)
        let harness = Harness()
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: [.borderless],
                              backing: .buffered, defer: false)
        window.contentView = NSHostingView(rootView: HarnessView(harness: harness))
        // On screen for AppKit, nowhere the user can see it; borderless, so it never takes key.
        window.setFrameOrigin(CGPoint(x: -20_000, y: -20_000))
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }
        window.contentView?.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))

        let cell = GridPicture(grid: Self.grid, viewSize: size, workArea: nil, margins: .none)
            .rect(column: 0, row: 0)
        let point = CGPoint(x: cell.midX, y: size.height - cell.midY)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseDragged, .leftMouseUp] {
            let event = NSEvent.mouseEvent(with: type, location: point, modifierFlags: [],
                                           timestamp: ProcessInfo.processInfo.systemUptime,
                                           windowNumber: window.windowNumber, context: nil,
                                           eventNumber: 0, clickCount: 1, pressure: 1)!
            window.sendEvent(event)
            RunLoop.main.run(until: Date().addingTimeInterval(0.03))
        }
        #expect(harness.committed == [CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)])
    }

    // MARK: - 팔레트

    /// 위 가장자리처럼 타일이 가로로 늘어설 때, 첫 타일은 컨트롤러가 셈한 왼쪽 자리에 그려진다 — 포인터가
    /// 올라간 타일과 빛나는 타일이 같다.
    @Test
    func paletteTilesStayWhereTheControllerCountsThem() throws {
        let half = GridDimensions(columns: 2, rows: 1)
        let model = CornerPaletteModel()
        model.items = [PalettePlace(id: UUID(), grid: half, area: CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)),
                       PalettePlace(id: UUID(), grid: half, area: CellArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1))]
        let first = CGRect(x: 12, y: 12, width: 120, height: 84)
        let second = first.offsetBy(dx: first.width + 10, dy: 0)
        model.tileFrames = [first, second]
        let size = CGSize(width: second.maxX + 12, height: first.maxY + 12)

        func render(hovered: Int?) throws -> NSBitmapImageRep {
            model.hovered = hovered
            let renderer = ImageRenderer(content: CornerPaletteView(model: model)
                .frame(width: size.width, height: size.height)
                .environment(\.layoutDirection, .rightToLeft))
            renderer.scale = 1
            return NSBitmapImageRep(cgImage: try #require(renderer.cgImage))
        }
        let plain = try render(hovered: nil), lit = try render(hovered: 0)

        /// How many sampled pixels in `rect` the lit tile changed.
        func changes(in rect: CGRect) -> Int {
            func rgba(_ rep: NSBitmapImageRep, _ x: Int, _ y: Int) -> [CGFloat] {
                guard let colour = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return [] }
                return [colour.redComponent, colour.greenComponent, colour.blueComponent, colour.alphaComponent]
            }
            var count = 0
            for y in stride(from: Int(rect.minY), to: Int(rect.maxY), by: 2) {
                for x in stride(from: Int(rect.minX), to: Int(rect.maxX), by: 2) {
                    let a = rgba(plain, x, y), b = rgba(lit, x, y)
                    if a.count != b.count || zip(a, b).contains(where: { abs($0 - $1) > 0.02 }) { count += 1 }
                }
            }
            return count
        }
        #expect(changes(in: first) > 0)
        #expect(changes(in: second.insetBy(dx: 12, dy: 12)) == 0)
    }

    // MARK: - 화살표

    /// 오른쪽에서 왼쪽으로 쓰는 언어의 번역에는 ▸ · → 가 없다 — 둘은 저절로 뒤집히지 않아(Unicode
    /// `Bidi_Mirrored=No`) RTL 줄에서 거꾸로 가리킨다. ◂ · ← 를 쓴다. 어느 언어가 RTL 인지는 Foundation 이
    /// 말하므로, RTL 언어를 더하면 이 테스트가 그대로 그 언어를 본다.
    @Test
    func rightToLeftTranslationsPointTheWayTheyRead() {
        let bundle = Bundle.main
        let languages = bundle.localizations.filter {
            Locale.Language(identifier: $0).characterDirection == .rightToLeft
        }
        // 비면 아래는 아무것도 보지 않는다.
        #expect(!languages.isEmpty)
        for language in languages {
            for table in ["Localizable", "InfoPlist"] {
                for type in ["strings", "stringsdict"] {
                    guard let path = bundle.path(forResource: table, ofType: type, inDirectory: nil,
                                                 forLocalization: language),
                          let contents = NSDictionary(contentsOfFile: path) else { continue }
                    for (key, value) in Self.texts(in: contents) where value.contains(where: { "▸→".contains($0) }) {
                        Issue.record("\(language) \(table).\(type): \(key) — \(value)")
                    }
                }
            }
        }
    }

    /// Every string value in a strings or stringsdict table, with the key it sits under.
    private static func texts(in dictionary: NSDictionary, under parent: String = "") -> [(String, String)] {
        dictionary.flatMap { key, value -> [(String, String)] in
            let name = parent.isEmpty ? "\(key)" : "\(parent) › \(key)"
            switch value {
            case let text as String: return [(name, text)]
            case let nested as NSDictionary: return texts(in: nested, under: name)
            default: return []
            }
        }
    }
}
