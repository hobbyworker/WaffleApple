//
//  CornerPaletteModel.swift
//  WaffleKit — Presentation / CornerPalette
//
//  What the palette shows: large tiles along the screen edge, one per place, and which one
//  the pointer is over. The pointer never touches the palette — the drag belongs to the
//  window being moved — so `CornerPaletteController` says which tile it is over.
//

import CoreGraphics
import Observation

@MainActor
@Observable
public final class CornerPaletteModel {
    public var items: [PalettePlace] = []
    /// Each tile's frame inside the palette window, top-left space.
    public var tileFrames: [CGRect] = []
    public var hovered: Int?
    /// The work area's shape, so the little screen in each tile looks like the real one.
    public var workArea = CGSize(width: 16, height: 10)

    public init() {}
}
