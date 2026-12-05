//
//  GridPreferencePane.swift
//  Waffle — Views / Settings
//
//  Settings ▸ Grid: the grid the panel opens with, its opacity and how it behaves. The
//  margins every placement keeps are Settings ▸ Margins. Every value it binds is
//  `GridSettingsViewModel`'s.
//

import Presentation
import SwiftUI

struct GridPreferencePane: View {
    @Bindable var settings: GridSettingsViewModel

    var body: some View {
        Form {
            Section {
                LabeledContent("Columns") {
                    GridSizeSlider(value: $settings.columns, sliderWidth: 180)
                }
                LabeledContent("Rows") {
                    GridSizeSlider(value: $settings.rows, sliderWidth: 180)
                }
                Toggle("Start the panel with this grid every time", isOn: $settings.startsWithDefaultGrid)
            } header: {
                Text("Grid")
            } footer: {
                Text("When this is on, columns and rows can't be changed in the panel. When it's off, the panel keeps the grid you last set in it.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            Section {
                OpacitySlider("Grid", value: $settings.gridOpacity)
                OpacitySlider("Background", value: $settings.backgroundOpacity)
            } header: {
                Text("Opacity")
            } footer: {
                Text("The grid and the rest of the panel have their own opacity. The lower the value, the more the windows behind show through.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            Section {
                Toggle("Keep the panel open until dismissed", isOn: $settings.keepsPanelOpen)
                Toggle("Preview where the window will land", isOn: $settings.showsResizePreview)
            } header: {
                Text("Panel")
            } footer: {
                Text("With the panel kept open, you can arrange one window after another. Press Esc to close it.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

private struct OpacitySlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double

    init(_ title: LocalizedStringKey, value: Binding<Double>) {
        self.title = title
        self._value = value
    }

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 8) {
                Slider(value: $value, in: GridSettingsViewModel.opacityRange, step: 0.05)
                    .frame(width: 180)
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 40, alignment: .trailing)
            }
        }
    }
}
