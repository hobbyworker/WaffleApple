//
//  ShortcutsPreferencePane.swift
//  Waffle — Views / Settings
//
//  Settings ▸ Shortcuts: the saved layouts, the editor for one, and screen cycling.
//

import KeyboardShortcuts
import Presentation
import SwiftUI

/// The recorders are KeyboardShortcuts' own views, bound to the keys the store keeps; these say a
/// combination the way the recorders do.
extension ShortcutKeys {
    /// The recorder's own form of the keys.
    var shortcut: KeyboardShortcuts.Shortcut {
        KeyboardShortcuts.Shortcut(carbonKeyCode: keyCode, carbonModifiers: modifiers)
    }

    init(_ shortcut: KeyboardShortcuts.Shortcut) {
        self.init(keyCode: shortcut.carbonKeyCode, modifiers: shortcut.carbonModifiers)
    }

    /// The keys as the keyboard in use writes them ("⌃⌥←") — what the recorder shows for them.
    var symbols: String { shortcut.description }
}

extension ShortcutProblem {
    /// What a recorder says when it won't take the keys: who has them already.
    var refusal: KeyboardShortcuts.ValidationResult {
        switch self {
        case .gridPanel: Self.usedBy(String(localized: "Show Grid Panel"))
        case .layout(let name): Self.usedBy(name)
        case .otherApp: .disallow(reason: String(localized: "This shortcut is used by macOS or another app."))
        }
    }

    private static func usedBy(_ owner: String) -> KeyboardShortcuts.ValidationResult {
        .disallow(reason: String(localized: "This shortcut is already used by “\(owner)”.",
                                 comment: "%@ is a layout shortcut's name, or Show Grid Panel."))
    }
}

extension KeyboardShortcuts.ConflictPolicy {
    /// The recorders leave macOS's own shortcuts to the view model's check, which refuses them with
    /// another app's (`ShortcutProblem.otherApp`) in the app's own words. The app's menu stays the
    /// recorder's to refuse.
    static var appsOwn: Self { Self(systemShortcut: .allow) }
}

struct ShortcutsPreferencePane: View {
    let store: LayoutShortcutStore
    @Bindable var settings: GridSettingsViewModel

    @State private var selection: UUID?
    @State private var editing: LayoutEditor?
    /// While the list has no selection it also has no focus, and the first click on a
    /// row's switch only wakes the list up. Giving it focus up front makes that first
    /// click count.
    @FocusState private var listIsFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            List(selection: $selection) {
                ForEach(store.layouts) { layout in
                    LayoutShortcutRow(layout: layout, store: store).tag(layout.id)
                }
                // Drag a row to reorder. The order means nothing to the shortcuts themselves.
                .onMove { store.move(fromOffsets: $0, toOffset: $1) }
            }
            .focused($listIsFocused)
            .onAppear { listIsFocused = true }
            .contextMenu(forSelectionType: UUID.self) { ids in
                if let id = ids.first {
                    Button("Edit…") { edit(id) }
                    Button("Delete") { store.delete(id: id) }
                }
            } primaryAction: { ids in
                if let id = ids.first { edit(id) }
            }
            .overlay {
                if store.layouts.isEmpty {
                    ContentUnavailableView {
                        Label("No Layout Shortcuts", systemImage: "rectangle.split.3x3")
                    } description: {
                        Text("Save the layouts you use often, and send the front window to one with a single shortcut.")
                    }
                }
            }

            HStack(spacing: 8) {
                Button("New…") {
                    editing = store.newLayoutEditor()
                }
                Button("Edit…") { if let selection { edit(selection) } }
                    .disabled(selection == nil)
                Button("Delete") {
                    if let selection { store.delete(id: selection) }
                    selection = nil
                }
                .disabled(selection == nil)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            Divider()

            Form {
                Section {
                    Toggle("Press the same shortcut again to move to the next screen", isOn: $settings.cyclesScreens)
                } footer: {
                    Text("With several displays, pressing a layout shortcut again sends the window to the same spot on the next screen, and around again.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .frame(height: 120)
        }
        .sheet(item: $editing) { editor in
            LayoutShortcutEditor(editor: editor) { saved in selection = saved }
        }
    }

    private func edit(_ id: UUID) {
        editing = store.editor(for: id)
    }
}

private struct LayoutShortcutRow: View {
    let layout: LayoutItem
    /// For the row's switch — the store owns the change.
    let store: LayoutShortcutStore

    private var keys: String? {
        store.keys(of: layout.id)?.symbols
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(layout.name).font(.headline)
                HStack(spacing: 6) {
                    if let keys {
                        Text(verbatim: keys).monospaced()
                    } else {
                        Text("No shortcut")
                    }
                    if layout.isGlobal { Text("· Global") }
                }
                .font(.callout)
                .foregroundStyle(.secondary)
            }
            .opacity(layout.isEnabled ? 1 : 0.5)
            Spacer()
            // On/off without opening the editor. The switch itself stays fully opaque so
            // a turned-off row still reads as something you can turn back on.
            Toggle("Enable shortcut",
                   isOn: Binding(get: { layout.isEnabled }, set: { store.setEnabled($0, id: layout.id) }))
                .toggleStyle(.switch)
                .controlSize(.mini)   // a row accessory, not the pane's main control
                .labelsHidden()
            GridThumbnail(grid: layout.grid, area: layout.area)
                .frame(width: 64, height: 40)
                .opacity(layout.isEnabled ? 1 : 0.5)
        }
        .padding(.vertical, 4)
    }
}

/// The sheet that makes or changes a layout. What it holds, whether it can be saved and where the
/// recorded keys go are `LayoutEditor`'s; this draws it and passes the input on.
private struct LayoutShortcutEditor: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var editor: LayoutEditor
    /// The saved layout's id.
    let onSave: (UUID) -> Void

    /// The editor grid takes the main screen's shape, like the panel does.
    private var gridHeight: CGFloat {
        let frame = NSScreen.main?.visibleFrame ?? CGRect(x: 0, y: 0, width: 16, height: 10)
        return min(max(440 * frame.height / max(frame.width, 1), 180), 320)
    }

    var body: some View {
        // Read here, so the recorder follows the recording as kept.
        let recordedKeys = editor.recordedKeys
        VStack(alignment: .leading, spacing: 14) {
            Text(editor.isNew ? "New Layout Shortcut" : "Edit Layout Shortcut")
                .font(.title3.weight(.semibold))

            HStack(spacing: 12) {
                TextField("Name", text: $editor.name)
                    .textFieldStyle(.roundedBorder)
                KeyboardShortcuts.Recorder(shortcut: Binding(
                    get: { recordedKeys?.shortcut },
                    set: { editor.record($0.map(ShortcutKeys.init)) }))
                    .shortcutValidation { editor.keysProblem(ShortcutKeys($0))?.refusal ?? .allow }
                    .keyboardShortcutsConflictPolicy(.appsOwn)
            }

            // Twelve stops need the full width. `Grid` lines the sliders up.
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
                Toggle("Enable shortcut", isOn: $editor.isEnabled)
                Spacer()
                Toggle("Global shortcut", isOn: $editor.isGlobal)
            }
            Text("A global shortcut works anywhere. Turned off, it works only while the grid panel has focus.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Button("Cancel") {
                    editor.cancel()
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    guard let saved = editor.save() else { return }
                    onSave(saved.id)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!editor.canSave)
            }
        }
        .padding(20)
        .frame(width: 480)
        .textContentType(.noAutoFill)   // a sheet is a window of its own
        .onAppear {
            editor.begin()
        }
    }
}
