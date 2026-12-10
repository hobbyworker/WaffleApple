//
//  GridPanelView.swift
//  Waffle — Views / Panel
//
//  The grid panel's content: which window it's for, the grid, the grid size, and a notice from
//  outside the repository at its foot while the model says so. Everything that happens is handed
//  to `GridPanelController` through `Actions`; what it shows is `GridPanelModel`.
//

import AppKit
import Presentation
import SwiftUI

struct GridPanelView: View {
    struct Actions {
        var dragStarted: () -> Void
        var selectionChanged: (CellArea?) -> Void
        var commit: (CellArea) -> Void
        var gridChanged: (GridDimensions) -> Void
        var toggleGridControls: () -> Void
        var keepsPanelOpenChanged: (Bool) -> Void
        var showsResizePreviewChanged: (Bool) -> Void
        var openSettings: () -> Void
        var close: () -> Void
        /// The notice's own close.
        var closeNotice: () -> Void
        /// A pane of Settings asked for from the panel — the notice's action, the feature's button.
        var openPane: () -> Void
        /// Before each drag step — see `GridSelectionView.beforeDragStep`.
        var beforeDragStep: () -> Void = {}
    }

    @Bindable var model: GridPanelModel
    let actions: Actions
    /// A feature from outside this repository, as this build has it — the notice at the foot is its.
    let extraFeature: (any ExtraFeature)?

    /// The pane Settings shows — the screen's own, written before Settings comes up on a pane the
    /// notice asks for, as the app menu's About item does.
    @AppStorage(PreferenceTab.storageKey) private var settingsPane: String?

    /// Whether the pointer is on the close button — the only time the Esc hint shows.
    @State private var isPointingAtClose = false
    /// The same for the gear under the grid.
    @State private var isPointingAtGear = false
    /// The same for the feature's button beside the gear.
    @State private var isPointingAtExtra = false

    /// The least room between the hint beside the gear and the centred handle; with less —
    /// a long language's words, a panel on a rotated display — the hint is left out.
    private static let hintGap: CGFloat = 8
    /// The centred handle's width and the buttons' at the line's end — measured, so the hint
    /// shows only where it fits between them.
    @State private var handleWidth: CGFloat = 0
    @State private var buttonsWidth: CGFloat = 0
    /// The notice at the foot is never narrower than this — its words and buttons share one line. On a
    /// rotated display the panel grows wider than the grid while it shows one.
    private static let noticeMinWidth: CGFloat = 320
    /// macOS's Reduce Motion — the only thing that turns the panel's fades off.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let gridSize = GridPanelModel.gridSize(forAspect: model.screenAspect)
        VStack(spacing: 12) {
            header
                .opacity(model.backgroundOpacity)
            grid(gridSize)
            gridControls(width: gridSize.width)
                .opacity(model.backgroundOpacity)
            if model.showsNotice, let extraFeature {
                notice(from: extraFeature, width: max(gridSize.width, Self.noticeMinWidth))
                    .opacity(model.backgroundOpacity)
            }
        }
        .padding(16)
        // Pinned to the top and free to shrink, so the window can grow and shrink
        // around the controls without moving the header. A fixed-size root would also
        // hold the hosting view at its old height.
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .top)
        // The surface everywhere except under the grid, which brings its own. Cutting a
        // hole is what makes the two opacities independent — stacked, the grid could
        // only ever be the more solid of the two.
        .backgroundPreferenceValue(GridBoundsKey.self) { anchor in
            GeometryReader { proxy in
                PanelBackground(opacity: model.backgroundOpacity)
                    .clipShape(SurfaceAroundGrid(hole: anchor.map { proxy[$0] } ?? .null),
                               style: FillStyle(eoFill: true))
            }
            // The hole is a path, drawn from the left. Right to left, the anchor would be read from
            // the right and the hole land mirrored — hidden only while the grid sits centred.
            .environment(\.layoutDirection, .leftToRight)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// The grid on its own patch of surface. The drawing fades with SwiftUI's opacity
    /// and the surface with its own `alphaValue`, so neither is faded twice.
    private func grid(_ size: CGSize) -> some View {
        GridSelectionView(grid: model.grid, selection: $model.selection,
                          workArea: model.workArea, margins: model.margins,
                          onDragStart: actions.dragStarted,
                          onChange: actions.selectionChanged, onCommit: actions.commit,
                          beforeDragStep: actions.beforeDragStep)
            .frame(width: size.width, height: size.height)
            .opacity(model.gridOpacity)
            .background(PanelBackground(opacity: model.gridOpacity))
            .anchorPreference(key: GridBoundsKey.self, value: .bounds) { $0 }
    }

    /// The header's app icon, in points. The controller reads the icon at this size in the panel
    /// screen's pixels (`CompositionRoot`).
    static let iconSide: CGFloat = 18

    /// The icon of the app whose window the panel will move, from the pixels the model holds.
    private var targetIcon: NSImage? {
        model.targetIcon.flatMap(Self.image(of:))
    }

    /// The pixels as an image of `iconSide` points.
    static func image(of icon: AppIconImage) -> NSImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(icon.pixels) as CFData),
              let image = CGImage(width: icon.width, height: icon.height, bitsPerComponent: 8, bitsPerPixel: 32,
                                  bytesPerRow: icon.width * 4, space: space,
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        else { return nil }
        return NSImage(cgImage: image, size: NSSize(width: iconSide, height: iconSide))
    }

    private var header: some View {
        HStack(spacing: 8) {
            if let icon = targetIcon {
                Image(nsImage: icon).resizable().frame(width: Self.iconSide, height: Self.iconSide)
            }
            Group {
                // An app's name is shown as-is — it is not a string to translate.
                if let name = model.targetName {
                    Text(verbatim: name)
                } else {
                    Text("No window to arrange")
                }
            }
            .font(.headline)
            .lineLimit(1)
            Spacer()
            // The Esc hint fades in beside the close button only while the pointer is
            // on it. No tooltip — it would say the same thing a second later.
            if isPointingAtClose {
                Text("Esc to close")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
                    .accessibilityHidden(true)  // the button's hint says it
            }
            Button(action: actions.close) {
                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Close")
            .accessibilityHint("Esc to close")
            .onHover { pointing in
                guard !reduceMotion else {
                    isPointingAtClose = pointing
                    return
                }
                withAnimation(.easeInOut(duration: 0.15)) { isPointingAtClose = pointing }
            }
        }
    }

    /// The columns/rows controls, folded behind a handle under the grid and remembered
    /// (`GridPanelController.toggleGridControls`). They unfold *below* the handle so the handle
    /// stays under the pointer either way.
    private func gridControls(width: CGFloat) -> some View {
        VStack(spacing: 8) {
            // The handle stays centred; the gear rides the same line at the trailing
            // edge, under the header's close button. Laid over the handle's line rather
            // than beside the handle, and taking no room of its own — the buttons are
            // taller than the handle, and the line would grow and push the handle down
            // as they come and go.
            Button(action: actions.toggleGridControls) {
                HStack(spacing: 4) {
                    Text(verbatim: "\(model.grid.columns)×\(model.grid.rows)")
                        .monospacedDigit()
                    Image(systemName: "chevron.down")
                        .imageScale(.small)
                        .rotationEffect(.degrees(model.showsGridControls ? 180 : 0))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .help(gridControlsHint)
            .accessibilityLabel("Grid Size")
            .accessibilityValue(Text(verbatim: "\(model.grid.columns) × \(model.grid.rows)"))
            .accessibilityHint(gridControlsHint)
            .background(GeometryReader { proxy in
                Color.clear.preference(key: HandleWidthKey.self, value: proxy.size.width)
            })
            .onPreferenceChange(HandleWidthKey.self) { measured in
                MainActor.assumeIsolated { handleWidth = measured }
            }
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                if model.showsGridControls {
                    let extra = extraFeature?.panelButton()
                    HStack(spacing: 6) {
                        // Same as the close button's Esc hint: it fades in beside the
                        // icon while the pointer is on it, and no tooltip repeats it.
                        // The feature's button sits left of the gear; the hint names
                        // whichever the pointer is on — where it fits beside the handle.
                        if isPointingAtGear {
                            hint(Text("Open Settings"), room: hintRoom(width))
                        } else if isPointingAtExtra, let extra {
                            hint(Text(verbatim: extra.name), room: hintRoom(width))
                        }
                        HStack(spacing: 6) {
                            if let extra {
                                Button {
                                    settingsPane = extra.pane
                                    actions.openPane()
                                } label: {
                                    Image(systemName: extra.symbol)
                                        .imageScale(.medium)
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel(Text(verbatim: extra.name))
                                .onHover { pointing in
                                    guard !reduceMotion else {
                                        isPointingAtExtra = pointing
                                        return
                                    }
                                    withAnimation(.easeInOut(duration: 0.15)) { isPointingAtExtra = pointing }
                                }
                            }
                            Button(action: actions.openSettings) {
                                // Filled, like the header's `xmark.circle.fill`: a body of
                                // colour reads over a busy screen where an outline washes
                                // out. Same `.secondary` as the ✕, so the two sit on the
                                // same vertical line at the same weight.
                                Image(systemName: "gearshape.fill")
                                    .imageScale(.medium)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Open Settings")
                            .onHover { pointing in
                                guard !reduceMotion else {
                                    isPointingAtGear = pointing
                                    return
                                }
                                withAnimation(.easeInOut(duration: 0.15)) { isPointingAtGear = pointing }
                            }
                        }
                        .background(GeometryReader { proxy in
                            Color.clear.preference(key: ButtonsWidthKey.self, value: proxy.size.width)
                        })
                        .onPreferenceChange(ButtonsWidthKey.self) { measured in
                            MainActor.assumeIsolated { buttonsWidth = measured }
                        }
                    }
                    // Fills the row so the icon lands on the trailing edge — the same
                    // edge the header's ✕ sits on, both inside the panel's padding.
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .transition(.opacity)
                }
            }

            if model.showsGridControls {
                VStack(spacing: 6) {
                    // Twelve stops need the full width. `Grid` lines the sliders up.
                    Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 6) {
                        GridRow {
                            Text("Columns").foregroundStyle(.secondary)
                            GridSizeSlider(value: gridBinding(\.columns))
                        }
                        GridRow {
                            Text("Rows").foregroundStyle(.secondary)
                            GridSizeSlider(value: gridBinding(\.rows))
                        }
                    }
                    .disabled(model.gridIsFixed)
                    // A fixed width, not a max: otherwise the panel is sized for one
                    // long line and the wrapped text is cut off.
                    if model.gridIsFixed {
                        Text("“Start the panel with this grid every time” is on in Settings ▸ Grid, so the grid can't be changed here.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(width: width)
                    }

                    Divider().frame(width: width)

                    // The same two switches as Settings ▸ Grid ▸ Panel, within reach of
                    // the panel they govern. Same keys, so the words are already translated.
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Keep the panel open until dismissed",
                               isOn: toggleBinding(model.keepsPanelOpen, actions.keepsPanelOpenChanged))
                        Toggle("Preview where the window will land",
                               isOn: toggleBinding(model.showsResizePreview, actions.showsResizePreviewChanged))
                    }
                    .toggleStyle(.checkbox)
                    .font(.caption)
                    .frame(width: width, alignment: .leading)
                }
                .font(.callout)
                .transition(.opacity)
            }
        }
    }

    /// The feature's notice under a divider. A pane it asks for brings Settings up on that pane, as
    /// the gear does.
    private func notice(from feature: any ExtraFeature, width: CGFloat) -> some View {
        VStack(spacing: 10) {
            Divider()
            feature.panelNotice(openPane: { pane in
                settingsPane = pane
                actions.openPane()
            }, close: { actions.closeNotice() })
        }
        .frame(width: width)
        .transition(.opacity)
    }

    /// Room for the hint left of the buttons: from the handle's end, with `hintGap` to spare.
    private func hintRoom(_ width: CGFloat) -> CGFloat {
        (width - handleWidth) / 2 - buttonsWidth - 6 - Self.hintGap
    }

    /// The hint beside the buttons — shown only when it fits in `room`.
    private func hint(_ text: Text, room: CGFloat) -> some View {
        ViewThatFits(in: .horizontal) {
            text
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize()
            Color.clear.frame(width: 0, height: 0)
        }
        .frame(maxWidth: max(0, room), alignment: .trailing)
        .transition(.opacity)
        .accessibilityHidden(true)
    }

    private var gridControlsHint: LocalizedStringKey {
        model.showsGridControls ? "Hide Columns and Rows" : "Show Columns and Rows"
    }

    /// Reads the model, writes through the controller — the setting is the one place
    /// the value lives, and the model follows from there. `Binding`'s setter is
    /// `@Sendable`, so the action is called rather than handed over.
    private func toggleBinding(_ value: Bool, _ change: @escaping (Bool) -> Void) -> Binding<Bool> {
        Binding(get: { value }, set: { on in MainActor.assumeIsolated { change(on) } })
    }

    /// A binding to one dimension that reports the whole new grid.
    private func gridBinding(_ dimension: KeyPath<GridDimensions, Int>) -> Binding<Int> {
        Binding(
            get: { model.grid[keyPath: dimension] },
            set: { value in
                let grid = dimension == \GridDimensions.columns
                    ? GridDimensions(columns: value, rows: model.grid.rows)
                    : GridDimensions(columns: model.grid.columns, rows: value)
                actions.gridChanged(grid)
            })
    }
}

/// A width measured in the panel — the centred handle's, the buttons' at the line's end.
/// `nonisolated` because `PreferenceKey`'s requirements are.
private nonisolated struct HandleWidthKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private nonisolated struct ButtonsWidthKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Where the grid sits inside the panel, so the surface behind can leave that
/// rectangle to it. `nonisolated` because `PreferenceKey`'s requirements are.
private nonisolated struct GridBoundsKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

/// The panel with the grid's rectangle taken out, even-odd filled so the inner
/// rectangle is a hole. A null hole (the first render) leaves the surface whole.
/// `nonisolated` because `Shape.path(in:)` is.
private nonisolated struct SurfaceAroundGrid: Shape {
    let hole: CGRect

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        if !hole.isNull, !hole.isEmpty { path.addRect(hole) }
        return path
    }
}

/// Translucent panel material that follows the window's appearance.
///
/// The opacity is the view's own `alphaValue`, not SwiftUI's `.opacity`: the blur is
/// drawn by the window server, and fading the view is what lets it give way.
private struct PanelBackground: NSViewRepresentable {
    let opacity: Double

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        view.alphaValue = opacity
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.alphaValue = opacity
    }
}
