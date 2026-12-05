//
//  Screens.swift
//  WaffleKit — Domain / Entities
//
//  A display: an identity, two rectangles in the TOP-LEFT global space window
//  positions come in (y down), and how many pixels make a point on it. AppKit counts the
//  other way; `ScreenSpace` turns one into the other — applied where AppKit's points are read
//  and where the app's own windows are placed, the flip itself kept here once.
//

import CoreGraphics

public struct DisplayScreen: Hashable, Sendable {
    public let id: UInt32
    public let frame: CGRect
    /// The display minus the menu bar and the Dock — what windows are laid out in.
    public let workArea: CGRect
    /// How many pixels make one point on this display — 2 on a Retina display.
    public let scale: CGFloat

    public init(id: UInt32, frame: CGRect, workArea: CGRect, scale: CGFloat = 1) {
        self.id = id
        self.frame = frame
        self.workArea = workArea
        self.scale = scale
    }
}

/// AppKit counts the same points from the primary display's BOTTOM-left with y up — the screens it reports, the
/// pointer, and the app's own windows. One flip turns either space into the other.
public enum ScreenSpace {
    /// `rect` in the other space, given the primary display's height — the display both spaces start from.
    public static func flipped(_ rect: CGRect, primaryHeight: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
    }

    /// `point` in the other space (above).
    public static func flipped(_ point: CGPoint, primaryHeight: CGFloat) -> CGPoint {
        CGPoint(x: point.x, y: primaryHeight - point.y)
    }
}

public enum ScreenArrangement {
    public static func screen(containing rect: CGRect, among screens: [DisplayScreen]) -> DisplayScreen? {
        func overlap(_ s: DisplayScreen) -> CGFloat {
            let i = s.frame.intersection(rect)
            return i.isNull ? 0 : i.width * i.height
        }
        if let best = screens.max(by: { overlap($0) < overlap($1) }), overlap(best) > 0 {
            return best
        }
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        return screens.min { distance($0.frame, centre) < distance($1.frame, centre) }
    }

    public static func screen(containing point: CGPoint, among screens: [DisplayScreen]) -> DisplayScreen? {
        screens.first { $0.frame.contains(point) }
            ?? screens.min { distance($0.frame, point) < distance($1.frame, point) }
    }

    public static func ordered(_ screens: [DisplayScreen]) -> [DisplayScreen] {
        screens.sorted {
            $0.frame.minX != $1.frame.minX ? $0.frame.minX < $1.frame.minX : $0.frame.minY < $1.frame.minY
        }
    }

    public static func screen(after id: UInt32, among screens: [DisplayScreen]) -> DisplayScreen? {
        let ordered = ordered(screens)
        guard let index = ordered.firstIndex(where: { $0.id == id }) else { return nil }
        return ordered[(index + 1) % ordered.count]
    }

    private static func distance(_ rect: CGRect, _ point: CGPoint) -> CGFloat {
        let dx = point.x - min(max(point.x, rect.minX), rect.maxX)
        let dy = point.y - min(max(point.y, rect.minY), rect.maxY)
        return dx * dx + dy * dy
    }
}
