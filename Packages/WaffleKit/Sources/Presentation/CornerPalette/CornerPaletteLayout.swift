//
//  CornerPaletteLayout.swift
//  WaffleKit — Presentation / CornerPalette
//
//  Where the palette's tiles go. Pure geometry in the top-left space, so it can be tested.
//

import CoreGraphics
import Domain

enum CornerPaletteLayout {
    /// Large on purpose: the tile is chosen with a window in tow.
    static let tileSize = CGSize(width: 120, height: 84)
    static let spacing: CGFloat = 10
    /// Off the screen edge, so the pointer leaves the edge — and macOS's tiling there —
    /// on its way to a tile.
    static let inset: CGFloat = 16
    /// Room around the tiles inside the window, for the hover growth and the shadow.
    static let margin: CGFloat = 12
    /// A pointer this close to the screen's edge is macOS's, not the palette's.
    static let edgeGuard: CGFloat = 3

    /// The tiles for `count` places at `spot`. At a corner they start at the corner and run
    /// along its side edge; at the left or right edge they run along it, centred on the
    /// pointer; along the top edge they run across, centred on the pointer. They shrink to
    /// fit a small work area rather than run off it.
    static func tileFrames(count: Int, at spot: ScreenSpot, pointer: CGPoint,
                           in workArea: CGRect) -> [CGRect] {
        guard count > 0 else { return [] }
        let gaps = spacing * CGFloat(count - 1)
        if spot == .top {
            let width = max(32, min(tileSize.width, ((workArea.width - 2 * inset - gaps) / CGFloat(count)).rounded(.down)))
            let x = centred(pointer.x, length: width * CGFloat(count) + gaps,
                            within: workArea.minX + inset...workArea.maxX - inset)
            return (0..<count).map { index in
                CGRect(x: x + CGFloat(index) * (width + spacing), y: workArea.minY + inset,
                       width: width, height: tileSize.height)
            }
        }
        let height = max(24, min(tileSize.height, ((workArea.height - 2 * inset - gaps) / CGFloat(count)).rounded(.down)))
        let x = spot.isLeft ? workArea.minX + inset : workArea.maxX - inset - tileSize.width
        let y: (Int) -> CGFloat
        if spot.isCorner {
            y = { index in
                let step = CGFloat(index) * (height + spacing)
                return spot.isTop ? workArea.minY + inset + step : workArea.maxY - inset - height - step
            }
        } else {
            let top = centred(pointer.y, length: height * CGFloat(count) + gaps,
                              within: workArea.minY + inset...workArea.maxY - inset)
            y = { index in top + CGFloat(index) * (height + spacing) }
        }
        return (0..<count).map { CGRect(x: x, y: y($0), width: tileSize.width, height: height) }
    }

    /// Where a run of `length` starts to sit centred on `point`, kept within `bounds`.
    private static func centred(_ point: CGFloat, length: CGFloat, within bounds: ClosedRange<CGFloat>) -> CGFloat {
        min(max(point - length / 2, bounds.lowerBound), max(bounds.upperBound - length, bounds.lowerBound))
    }

    /// The tile `point` is over. Each tile reaches halfway into the gaps and out to the
    /// screen edge it stands along, so the pointer needn't be exact — except right at the edge.
    static func tile(at point: CGPoint, among tiles: [CGRect], spot: ScreenSpot,
                     screen: CGRect) -> Int? {
        guard point.x - screen.minX > edgeGuard, screen.maxX - point.x > edgeGuard,
              point.y - screen.minY > edgeGuard, screen.maxY - point.y > edgeGuard
        else { return nil }
        return tiles.firstIndex { tile in
            let reach: CGRect
            if spot == .top {
                reach = CGRect(x: tile.minX - spacing / 2, y: screen.minY,
                               width: tile.width + spacing, height: tile.maxY + inset - screen.minY)
            } else if spot.isLeft {
                reach = CGRect(x: screen.minX, y: tile.minY - spacing / 2,
                               width: tile.maxX + inset - screen.minX, height: tile.height + spacing)
            } else {
                reach = CGRect(x: tile.minX - inset, y: tile.minY - spacing / 2,
                               width: screen.maxX - tile.minX + inset, height: tile.height + spacing)
            }
            return reach.contains(point)
        }
    }

    /// The window that holds `tiles`, with room around them.
    static func windowFrame(for tiles: [CGRect]) -> CGRect {
        tiles.reduce(CGRect.null) { $0.union($1) }.insetBy(dx: -margin, dy: -margin)
    }
}
