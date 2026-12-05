//
//  CornerPaletteView.swift
//  Waffle — Views / CornerPalette
//
//  What opens at a spot: large tiles along the screen edge, one per place — from the corner
//  at a corner, centred on the pointer at the middle of an edge. The pointer never touches
//  it — the drag belongs to the window being moved — so the controller says which tile it
//  is over.
//

import AppKit
import Presentation
import SwiftUI

struct CornerPaletteView: View {
    let model: CornerPaletteModel

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(model.items.indices, id: \.self) { index in
                if index < model.tileFrames.count {
                    let frame = model.tileFrames[index]
                    CornerPaletteTile(item: model.items[index], workArea: model.workArea,
                                      isHovered: model.hovered == index)
                        .frame(width: frame.width, height: frame.height)
                        .position(x: frame.midX, y: frame.midY)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // The frames are places on the screen, counted from the left like the controller's hit
        // test. In a right-to-left language `position` would count them from the right.
        .environment(\.layoutDirection, .leftToRight)
    }
}

private struct CornerPaletteTile: View {
    let item: PalettePlace
    let workArea: CGSize
    let isHovered: Bool

    private static var animates: Bool { !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    var body: some View {
        GridThumbnail(grid: item.grid, area: item.area)
            .aspectRatio(workArea.width / max(workArea.height, 1), contentMode: .fit)
            .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { plate }
        .scaleEffect(isHovered ? 1.06 : 1)
        .animation(Self.animates ? .easeOut(duration: 0.1) : nil, value: isHovered)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
    }

    private var plate: some View {
        shape.fill(.regularMaterial)
            .overlay { shape.fill(Color.accentColor.opacity(isHovered ? 0.18 : 0)) }
            .overlay {
                shape.strokeBorder(isHovered ? Color.accentColor : Color.primary.opacity(0.12),
                                   lineWidth: isHovered ? 2 : 1)
            }
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
    }
}
