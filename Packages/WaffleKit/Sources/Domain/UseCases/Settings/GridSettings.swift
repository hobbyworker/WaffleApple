//
//  GridSettings.swift
//  WaffleKit — Domain / UseCases / Settings
//
//  The grid, margin, panel and shortcut settings: each as the user set it, its default, and what
//  the placements and the panel make of them — margins switched on and off and kept to their
//  range, opacities kept where the panel stays visible.
//

import CoreGraphics

@MainActor
public final class GridSettings {
    public enum Default {
        public static let columns = 6
        public static let rows = 6
        public static let startsWithDefaultGrid = false
        public static let edgeMarginsEnabled = false
        public static let gapsEnabled = false
        public static let margin = 10
        public static let keepsPanelOpen = true
        public static let showsResizePreview = true
        public static let backgroundOpacity = 1.0
        public static let gridOpacity = 0.8
        public static let showsGridControls = false
        public static let cyclesScreens = false
    }

    /// Margins are whole points, 0…`maxMargin`.
    public nonisolated static let maxMargin = 200
    /// Below 30 % the panel gets hard to make out over a busy screen.
    public nonisolated static let opacityRange: ClosedRange<Double> = 0.3...1.0

    private let store: SettingsRepository

    public init(store: SettingsRepository) {
        self.store = store
    }

    // MARK: - As set

    /// Settings ▸ Grid's columns and rows — the panel's grid when it starts with this one, and a
    /// new layout's until one has been saved. Read within `GridSize.range`, whatever is stored.
    public var columns: Int {
        get { GridSize.clamp(store.int(.columns) ?? Default.columns) }
        set { store.set(newValue, for: .columns) }
    }

    public var rows: Int {
        get { GridSize.clamp(store.int(.rows) ?? Default.rows) }
        set { store.set(newValue, for: .rows) }
    }

    /// On: the panel's own columns and rows can't be changed, since a change there would be gone
    /// next time.
    public var startsWithDefaultGrid: Bool {
        get { store.bool(.startsWithDefaultGrid) ?? Default.startsWithDefaultGrid }
        set { store.set(newValue, for: .startsWithDefaultGrid) }
    }

    public var edgeMarginsEnabled: Bool {
        get { store.bool(.edgeMarginsEnabled) ?? Default.edgeMarginsEnabled }
        set { store.set(newValue, for: .edgeMarginsEnabled) }
    }

    public var gapsEnabled: Bool {
        get { store.bool(.gapsEnabled) ?? Default.gapsEnabled }
        set { store.set(newValue, for: .gapsEnabled) }
    }

    public var marginTop: Int {
        get { margin(.marginTop) }
        set { setMargin(newValue, .marginTop) }
    }

    public var marginLeft: Int {
        get { margin(.marginLeft) }
        set { setMargin(newValue, .marginLeft) }
    }

    public var marginBottom: Int {
        get { margin(.marginBottom) }
        set { setMargin(newValue, .marginBottom) }
    }

    public var marginRight: Int {
        get { margin(.marginRight) }
        set { setMargin(newValue, .marginRight) }
    }

    public var gapHorizontal: Int {
        get { margin(.gapHorizontal) }
        set { setMargin(newValue, .gapHorizontal) }
    }

    public var gapVertical: Int {
        get { margin(.gapVertical) }
        set { setMargin(newValue, .gapVertical) }
    }

    /// The panel's folded controls offer this as well as Settings ▸ Grid.
    public var keepsPanelOpen: Bool {
        get { store.bool(.keepsPanelOpen) ?? Default.keepsPanelOpen }
        set { store.set(newValue, for: .keepsPanelOpen) }
    }

    /// The panel's folded controls offer this as well as Settings ▸ Grid. Corner follows it too.
    public var showsResizePreview: Bool {
        get { store.bool(.showsResizePreview) ?? Default.showsResizePreview }
        set { store.set(newValue, for: .showsResizePreview) }
    }

    /// Whether the panel's columns and rows controls are unfolded. The panel sets it.
    public var showsGridControls: Bool {
        get { store.bool(.showsGridControls) ?? Default.showsGridControls }
        set { store.set(newValue, for: .showsGridControls) }
    }

    /// The grid's own opacity in the panel — within `opacityRange` both ways.
    public var gridOpacity: Double {
        get { Self.visible(store.double(.gridOpacity) ?? Default.gridOpacity) }
        set { store.set(Self.visible(newValue), for: .gridOpacity) }
    }

    /// The opacity of everything in the panel but the grid — within `opacityRange` both ways.
    public var backgroundOpacity: Double {
        get { Self.visible(store.double(.backgroundOpacity) ?? Default.backgroundOpacity) }
        set { store.set(Self.visible(newValue), for: .backgroundOpacity) }
    }

    /// Pressing a layout shortcut again moves the window on to the next screen.
    public var cyclesScreens: Bool {
        get { store.bool(.cyclesScreens) ?? Default.cyclesScreens }
        set { store.set(newValue, for: .cyclesScreens) }
    }

    // MARK: - What they make

    public var defaultGrid: GridSize {
        GridSize(columns: columns, rows: rows)
    }

    /// The grid the panel had last, when it doesn't start with the default one.
    public var lastGrid: GridSize {
        get {
            let fallback = defaultGrid
            return GridSize(columns: store.int(.lastColumns) ?? fallback.columns,
                            rows: store.int(.lastRows) ?? fallback.rows)
        }
        set {
            store.set(newValue.columns, for: .lastColumns)
            store.set(newValue.rows, for: .lastRows)
        }
    }

    /// The grid the panel opens with.
    public var panelGrid: GridSize {
        startsWithDefaultGrid ? defaultGrid : lastGrid
    }

    /// The grid a new layout starts on: the last saved layout's, or the default grid until one has
    /// been saved.
    public var lastLayoutGrid: GridSize {
        get {
            let fallback = defaultGrid
            return GridSize(columns: store.int(.lastLayoutColumns) ?? fallback.columns,
                            rows: store.int(.lastLayoutRows) ?? fallback.rows)
        }
        set {
            store.set(newValue.columns, for: .lastLayoutColumns)
            store.set(newValue.rows, for: .lastLayoutRows)
        }
    }

    /// The margins every placement keeps. A part that is switched off gives 0.
    public var margins: GridMargins {
        func value(_ margin: Int, if on: Bool) -> CGFloat {
            on ? CGFloat(margin) : 0
        }
        let edges = edgeMarginsEnabled, gaps = gapsEnabled
        return GridMargins(top: value(marginTop, if: edges), left: value(marginLeft, if: edges),
                           bottom: value(marginBottom, if: edges), right: value(marginRight, if: edges),
                           horizontalGap: value(gapHorizontal, if: gaps), verticalGap: value(gapVertical, if: gaps))
    }

    /// Calls `changed` whenever a setting may have changed, until the watch is cancelled.
    public func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        store.watchChanges(changed)
    }

    /// A margin is within 0…`maxMargin` both ways — whoever set it, a hand-edited file too.
    private func margin(_ setting: Setting) -> Int {
        Self.heldMargin(store.int(setting) ?? Default.margin)
    }

    private func setMargin(_ value: Int, _ setting: Setting) {
        store.set(Self.heldMargin(value), for: setting)
    }

    private static func heldMargin(_ value: Int) -> Int {
        min(max(value, 0), maxMargin)
    }

    private static func visible(_ opacity: Double) -> Double {
        min(max(opacity, opacityRange.lowerBound), opacityRange.upperBound)
    }
}
