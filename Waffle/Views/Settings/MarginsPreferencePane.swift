//
//  MarginsPreferencePane.swift
//  Waffle — Views / Settings
//
//  Settings ▸ Margins: how far windows are kept from the edges of the screen and from each
//  other — by the grid panel, the layout shortcuts and Corner alike. Every value it binds is
//  `GridSettingsViewModel`'s.
//

import Presentation
import SwiftUI

struct MarginsPreferencePane: View {
    @Bindable var settings: GridSettingsViewModel

    var body: some View {
        Form {
            Section {
                Toggle("Use edge margins", isOn: $settings.edgeMarginsEnabled)
                Group {
                    PointField("Top", value: $settings.marginTop)
                    PointField("Bottom", value: $settings.marginBottom)
                    PointField("Left", value: $settings.marginLeft)
                    PointField("Right", value: $settings.marginRight)
                }
                .disabled(!settings.edgeMarginsEnabled)
            } header: {
                Text("Screen Edges")
            } footer: {
                Text("Windows are placed this far from the edges of the screen. The slider moves in tens of points; type anything up to 200.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            Section {
                Toggle("Use gaps between windows", isOn: $settings.gapsEnabled)
                Group {
                    PointField("Between columns", value: $settings.gapHorizontal)
                    PointField("Between rows", value: $settings.gapVertical)
                }
                .disabled(!settings.gapsEnabled)
            } header: {
                Text("Between Windows")
            } footer: {
                Text("Windows placed side by side are kept this far apart. The slider moves in tens of points; type anything up to 200.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

/// A whole-point value: a slider over the everyday range, a field for the rest.
private struct PointField: View {
    let title: LocalizedStringKey
    @Binding var value: Int

    init(_ title: LocalizedStringKey, value: Binding<Int>) {
        self.title = title
        self._value = value
    }

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 8) {
                Slider(value: slider, in: 0...Double(GridSettingsViewModel.sliderMaxMargin),
                       step: Double(GridSettingsViewModel.marginStep))
                    .frame(width: 180)
                // Whatever is typed, the settings keep it within 0…200 and the field shows what they keep.
                TextField("", value: $value, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 52)
                Text(verbatim: "pt").foregroundStyle(.secondary)
            }
        }
    }

    /// A value past the slider's end pins it full; dragging pulls the value back in.
    private var slider: Binding<Double> {
        Binding(get: { Double(min(value, GridSettingsViewModel.sliderMaxMargin)) },
                set: { value = Int($0.rounded()) })
    }
}
