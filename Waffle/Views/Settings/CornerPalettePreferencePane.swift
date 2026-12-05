//
//  CornerPalettePreferencePane.swift
//  Waffle — Views / Settings
//
//  Settings ▸ Corner: the switch, every spot at once around a screen, and the places of the
//  one picked as small pictures, in the order they open out. A place is drawn on a grid,
//  as a layout shortcut's area is. Nothing else: the timings and sizes are the app's, and
//  the margins are Settings ▸ Margins'.
//

import Presentation
import SwiftUI
import UniformTypeIdentifiers

struct CornerPalettePreferencePane: View {
    @Bindable var settings: CornerPaletteSettingsViewModel
    @State private var spot = PaletteSpot.topLeft
    @State private var editing: PlaceEditor?
    /// The place being dragged to a new position, while it is.
    @State private var dragging: PalettePlace?

    /// Eight to a row; more wrap onto the next.
    private static let placeColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 8)

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    Toggle("Corner", isOn: $settings.isEnabled)
                } footer: {
                    Text("Drag a window into a corner of the screen and pause, and the places it can go open up. Let go over the one you want. Let go right away and macOS tiles it as usual.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .frame(height: 130)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                CornerBoard(selection: $spot) { shown in
                    settings.places(at: shown)
                }

                // Picking the spot above, its places below.
                Divider()

                // Two rows at most — `maxPlaces` and the add cell.
                LazyVGrid(columns: Self.placeColumns, alignment: .leading, spacing: 8) {
                    ForEach(settings.places(at: spot)) { item in
                        place(item)
                    }
                    addTile
                }
                // Room for the delete buttons that stand out past the top row.
                .padding(.top, 6).padding(.horizontal, 6)
                .frame(maxHeight: .infinity, alignment: .top)

                HStack {
                    Spacer()
                    // This spot only — the one whose places it sits under.
                    Button("Reset") {
                        settings.restoreDefaults(at: spot)
                    }
                }

                (settings.opens(at: spot)
                    ? Text("They open out from the corner in this order. Drag to reorder.")
                    : Text("Nothing opens at this corner — macOS tiles the window as usual."))
                    .font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .disabled(!settings.isEnabled)
        }
        .sheet(item: $editing) { editor in
            CornerPaletteItemEditor(editor: editor)
        }
    }

    /// One place: click to change it, drag to move it, its × to delete it. While it is being
    /// moved its × is hidden — on the picture that travels and on the one left behind.
    private func place(_ item: PalettePlace) -> some View {
        CornerPlaceTile(item: item, showsDelete: dragging?.id != item.id) { delete(item.id) }
            .onTapGesture { edit(item.id) }
            .contextMenu {
                Button("Edit…") { edit(item.id) }
                Button("Delete") { delete(item.id) }
            }
            .onDrag {
                dragging = item
                watchForDragEnd()
                // Seen by this app only: dropped on another one, it carries nothing.
                let provider = NSItemProvider()
                provider.registerDataRepresentation(forTypeIdentifier: UTType.data.identifier,
                                                    visibility: .ownProcess) { completion in
                    completion(Data(), nil)
                    return nil
                }
                return provider
            } preview: {
                CornerPlaceTile(item: item, showsDelete: false) {}
                    .frame(width: 49, height: 31)
            }
            .onDrop(of: [.data], delegate: CornerPlaceDrop(target: item.id, spot: spot, settings: settings,
                                                           dragging: $dragging))
    }

    /// Always last: adds a place, on the grid of the last one — dimmed once the two rows are
    /// full. A place dropped here goes last.
    private var addTile: some View {
        let canAdd = settings.canAddPlace(at: spot)
        return CornerAddTile(isEnabled: canAdd)
            .onTapGesture {
                guard canAdd else { return }
                editing = settings.newPlaceEditor(at: spot)
            }
            .onDrop(of: [.data], delegate: CornerPlaceDrop(target: nil, spot: spot, settings: settings,
                                                           dragging: $dragging))
    }

    /// A drag let go outside the grid — or out of the window — tells nothing, so the button
    /// coming up is the end of it: the × comes back.
    private func watchForDragEnd() {
        Task { @MainActor in
            while NSEvent.pressedMouseButtons & 1 != 0 {
                try? await Task.sleep(for: .milliseconds(50))
            }
            dragging = nil
        }
    }

    private func edit(_ id: UUID) {
        editing = settings.placeEditor(for: id, at: spot)
    }

    private func delete(_ id: UUID) {
        settings.delete(id, at: spot)
    }
}

/// Every spot at once, around a screen — laid out the way macOS lays out Hot Corners, with
/// the left, right and top edges between the corners. Each shows what opens there; the one
/// picked is the one whose list is below.
private struct CornerBoard: View {
    @Binding var selection: PaletteSpot
    let items: (PaletteSpot) -> [PalettePlace]

    private static let cardHeight: CGFloat = 28
    private static let spacing: CGFloat = 6

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            column(.topLeft, .left, .bottomLeft)
            VStack(spacing: Self.spacing) {
                card(.top)
                CornerScreen(selection: $selection)
                    .frame(height: Self.cardHeight * 2 + Self.spacing)
            }
            column(.topRight, .right, .bottomRight)
        }
        .padding(10)
        .background(Color.primary.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        // Spots are places on the screen, not reading order: right stays right.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func column(_ spots: PaletteSpot...) -> some View {
        VStack(spacing: Self.spacing) {
            ForEach(spots) { card($0) }
        }
    }

    private func card(_ spot: PaletteSpot) -> some View {
        CornerCard(spot: spot, items: items(spot), isSelected: selection == spot) {
            selection = spot
        }
        .frame(height: Self.cardHeight)
    }
}

/// One spot: what opens there, the first place on the spot's side — or a dash where macOS
/// is left to tile as usual.
private struct CornerCard: View {
    let spot: PaletteSpot
    let items: [PalettePlace]
    let isSelected: Bool
    let select: () -> Void

    /// As many as a card holds; past that, three and a count.
    private static let shownCount = 4

    var body: some View {
        Button(action: select) {
            HStack(spacing: 4) {
                if spot.opens(items) {
                    if !spot.isLeft { Spacer(minLength: 0) }
                    places
                    if !spot.isRight { Spacer(minLength: 0) }
                } else {
                    Text(verbatim: "—").foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color.primary.opacity(0.06),
                        in: shape)
            .overlay {
                if isSelected { shape.strokeBorder(Color.accentColor, lineWidth: 2) }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(spot.title))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 7, style: .continuous)
    }

    @ViewBuilder private var places: some View {
        let shown = Array(items.prefix(items.count > Self.shownCount ? Self.shownCount - 1 : Self.shownCount))
        let more = items.count - shown.count
        if spot.isRight, more > 0 { moreLabel(more) }
        ForEach(spot.isRight ? Array(shown.reversed()) : shown) { item in
            GridThumbnail(grid: item.grid, area: item.area)
                .frame(width: 26, height: 17)
        }
        if !spot.isRight, more > 0 { moreLabel(more) }
    }

    private func moreLabel(_ count: Int) -> some View {
        // Same in every language; `verbatim:` keeps it out of the catalog.
        Text(verbatim: "+\(count)")
            .font(.caption).monospacedDigit().foregroundStyle(.secondary)
    }
}

/// A screen with its spots marked — triangles at the corners, bars at the middle of the left,
/// right and top edges — the picked one in the accent colour. Clicking near a spot picks it too.
private struct CornerScreen: View {
    @Binding var selection: PaletteSpot

    /// The main screen's shape, within reason.
    private static var aspectRatio: CGFloat {
        let frame = NSScreen.main?.frame ?? CGRect(x: 0, y: 0, width: 16, height: 10)
        return min(max(frame.width / max(frame.height, 1), 1.3), 1.8)
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color.primary.opacity(0.16), Color.primary.opacity(0.08)],
                                         startPoint: .top, endPoint: .bottom))
                    .overlay {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.2), lineWidth: 1)
                    }
                ForEach(PaletteSpot.allCases) { spot in
                    mark(spot)
                        .padding(4)
                        .frame(maxWidth: .infinity, maxHeight: .infinity,
                               alignment: Self.alignment(of: spot))
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                if let spot = Self.spot(at: location, in: size) { selection = spot }
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func mark(_ spot: PaletteSpot) -> some View {
        let color = spot == selection ? Color.accentColor : Color.primary.opacity(0.35)
        if spot.isCorner {
            CornerMark(spot: spot).fill(color).frame(width: 12, height: 12)
        } else {
            Capsule().fill(color)
                .frame(width: spot == .top ? 18 : 4, height: spot == .top ? 4 : 18)
        }
    }

    private static func alignment(of spot: PaletteSpot) -> Alignment {
        switch spot {
        case .topLeft:     .topLeading
        case .top:         .top
        case .topRight:    .topTrailing
        case .left:        .leading
        case .right:       .trailing
        case .bottomLeft:  .bottomLeading
        case .bottomRight: .bottomTrailing
        }
    }

    /// Thirds across and down; the middle and the bottom middle are no spot.
    private static func spot(at point: CGPoint, in size: CGSize) -> PaletteSpot? {
        let column = point.x < size.width / 3 ? 0 : point.x > size.width * 2 / 3 ? 2 : 1
        let row = point.y < size.height / 3 ? 0 : point.y > size.height * 2 / 3 ? 2 : 1
        switch (row, column) {
        case (0, 0): return .topLeft
        case (0, 1): return .top
        case (0, 2): return .topRight
        case (1, 0): return .left
        case (1, 2): return .right
        case (2, 0): return .bottomLeft
        case (2, 2): return .bottomRight
        default:     return nil
        }
    }
}

/// The triangle a screen corner is marked with.
private nonisolated struct CornerMark: Shape {
    let spot: PaletteSpot

    func path(in rect: CGRect) -> Path {
        let x = spot.isLeft ? rect.minX : rect.maxX
        let y = spot.isTop ? rect.minY : rect.maxY
        var path = Path()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: spot.isLeft ? rect.maxX : rect.minX, y: y))
        path.addLine(to: CGPoint(x: x, y: spot.isTop ? rect.maxY : rect.minY))
        path.closeSubpath()
        return path
    }
}

/// One place in the picked spot's list, as a small picture of the screen, with its delete
/// button on the top-right corner.
private struct CornerPlaceTile: View {
    let item: PalettePlace
    let showsDelete: Bool
    let delete: () -> Void
    @State private var isHovered = false

    var body: some View {
        GridThumbnail(grid: item.grid, area: item.area)
            .padding(5)
            .aspectRatio(CornerAddTile.aspectRatio, contentMode: .fit)
            .background(Color.primary.opacity(isHovered ? 0.12 : 0.06), in: shape)
            .contentShape(shape)
            .onHover { isHovered = $0 }
            .overlay(alignment: .topTrailing) {
                if showsDelete { deleteButton }
            }
            .accessibilityElement(children: .contain)
            // Same in every language; `verbatim:` keeps it out of the catalog.
            .accessibilityLabel(Text(verbatim: "\(item.grid.columns) × \(item.grid.rows)"))
            .accessibilityAddTraits(.isButton)
    }

    private var deleteButton: some View {
        Button(action: delete) {
            Image(systemName: "xmark.circle.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.white, Color.secondary)
                .font(.system(size: 14))
        }
        .buttonStyle(.plain)
        .offset(x: 5, y: -5)
        .help(Text("Delete"))
        .accessibilityLabel(Text("Delete"))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
    }
}

/// The last cell of the grid, always there: a new place.
private struct CornerAddTile: View {
    static let aspectRatio: CGFloat = 1.6
    let isEnabled: Bool
    @State private var isHovered = false

    var body: some View {
        shape
            .strokeBorder(Color.primary.opacity(isEnabled && isHovered ? 0.45 : 0.25),
                          style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            .aspectRatio(Self.aspectRatio, contentMode: .fit)
            .overlay {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(shape)
            .onHover { isHovered = $0 }
            .help(Text("Add"))
            .accessibilityElement()
            .accessibilityLabel(Text("Add"))
            .accessibilityAddTraits(.isButton)
            .disabled(!isEnabled)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
    }
}

/// Moves the dragged place to where it is held, as it goes, and keeps the new order. Held
/// over the add cell (`target` nil), it goes last.
private struct CornerPlaceDrop: DropDelegate {
    let target: UUID?
    let spot: PaletteSpot
    let settings: CornerPaletteSettingsViewModel
    @Binding var dragging: PalettePlace?

    func dropEntered(info: DropInfo) {
        guard let dragging else { return }
        withAnimation(.easeOut(duration: 0.15)) {
            _ = settings.move(dragging.id, to: target, at: spot)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        dragging = nil
        return true
    }
}

/// New / edit sheet — the layout shortcut editor without the name and the keys: a grid
/// and an area on it. What can be saved, and where it goes, are `PlaceEditor`'s; this draws it
/// and passes the input on. Cancel leaves the list as it was.
private struct CornerPaletteItemEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var editor: PlaceEditor

    /// The editor grid takes the main screen's shape, like the panel does.
    private var gridHeight: CGFloat {
        let frame = NSScreen.main?.visibleFrame ?? CGRect(x: 0, y: 0, width: 16, height: 10)
        return min(max(440 * frame.height / max(frame.width, 1), 180), 320)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(editor.isNew ? "New Place" : "Edit Place")
                .font(.title3.weight(.semibold))

            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 6) {
                GridRow {
                    Text("Columns")
                    GridSizeSlider(value: Binding(get: { editor.grid.columns }, set: { editor.setColumns($0) }))
                }
                GridRow {
                    Text("Rows")
                    GridSizeSlider(value: Binding(get: { editor.grid.rows }, set: { editor.setRows($0) }))
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                GridSelectionView(grid: editor.grid, selection: $editor.area)
                    .frame(width: 440, height: gridHeight)
                Text("Drag across the grid to choose the area.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    editor.save()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!editor.canSave)
            }
        }
        .padding(20)
        .frame(width: 480)
    }
}
