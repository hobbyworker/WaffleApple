//
//  GridPanelView.swift
//  Waffle — Views / Panel
//
//  The grid panel's content: which window it's for, the grid, and the grid size.
//  Everything that happens is handed to `GridPanelController` through `Actions`;
//  what it shows is `GridPanelModel`.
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
        /// Before each drag step — see `GridSelectionView.beforeDragStep`.
        var beforeDragStep: () -> Void = {}
    }

    @Bindable var model: GridPanelModel
    let actions: Actions

    /// Whether the pointer is on the close button — the only time the Esc hint shows.
    @State private var isPointingAtClose = false
    /// The same for the gear under the grid.
    @State private var isPointingAtGear = false

    /// Narrower than this and the gear's hint would run into the centred handle, so the
    /// hint is left out. A rotated display is where the panel gets this narrow.
    private static let hintNeedsWidth: CGFloat = 280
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
            // edge, under the header's close button. Laid over the handle rather than
            // beside it, so the handle doesn't shift when the gear comes and goes.
            ZStack {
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

                if model.showsGridControls {
                    HStack(spacing: 6) {
                        // Same as the close button's Esc hint: it fades in beside the
                        // icon while the pointer is on it, and no tooltip repeats it.
                        // Left out on a narrow panel, where it would reach the handle.
                        if isPointingAtGear, width >= Self.hintNeedsWidth {
                            Text("Open Settings")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize()
                                .transition(.opacity)
                                .accessibilityHidden(true)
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
