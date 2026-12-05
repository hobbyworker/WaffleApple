//
//  GridSizeSlider.swift
//  Waffle — Views / Panel
//
//  One grid dimension as a slider over `GridDimensions.range`, shared by Settings and the panel.
//

import Presentation
import SwiftUI

struct GridSizeSlider: View {
    @Binding var value: Int
    var sliderWidth: CGFloat?

    private static let bounds = Double(GridDimensions.range.lowerBound)...Double(GridDimensions.range.upperBound)

    var body: some View {
        HStack(spacing: 8) {
            Slider(value: sliderValue, in: Self.bounds, step: 1)
                .frame(width: sliderWidth)
            Text(verbatim: "\(shown)")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 20, alignment: .trailing)
        }
    }

    /// A stored value outside `GridDimensions.range` shows as the nearest bound.
    private var shown: Int {
        GridDimensions.clamp(value)
    }

    private var sliderValue: Binding<Double> {
        Binding(get: { Double(shown) },
                set: { value = GridDimensions.clamp(Int($0.rounded())) })
    }
}
