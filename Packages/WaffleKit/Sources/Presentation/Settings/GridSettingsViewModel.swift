//
//  GridSettingsViewModel.swift
//  WaffleKit — Presentation / Settings
//
//  Settings ▸ Grid, ▸ Margins and the cycling switch of ▸ Shortcuts, as the screens bind them: each
//  value as the user set it — a margin past the slider, an opacity as typed — written the moment it
//  changes, and moved here the moment it changes anywhere else, the panel's own controls included.
//

import Domain
import Observation

@MainActor
@Observable
public final class GridSettingsViewModel {
    /// 1…12, as the panel's own sliders.
    public static let gridRange = GridDimensions.range
    /// Margins are whole points, 0…`maxMargin`.
    public static let maxMargin = GridSettings.maxMargin
    /// The sliders stop short of `maxMargin` and move in tens; a bigger margin is typed into the field.
    public static let sliderMaxMargin = 80
    public static let marginStep = 10
    /// Below 30 % the panel gets hard to make out over a busy screen.
    public static let opacityRange = GridSettings.opacityRange

    public var columns = GridSettings.Default.columns { didSet { write { $0.columns = columns } } }
    public var rows = GridSettings.Default.rows { didSet { write { $0.rows = rows } } }
    public var startsWithDefaultGrid = GridSettings.Default.startsWithDefaultGrid {
        didSet { write { $0.startsWithDefaultGrid = startsWithDefaultGrid } }
    }

    public var keepsPanelOpen = GridSettings.Default.keepsPanelOpen {
        didSet { write { $0.keepsPanelOpen = keepsPanelOpen } }
    }
    public var showsResizePreview = GridSettings.Default.showsResizePreview {
        didSet { write { $0.showsResizePreview = showsResizePreview } }
    }
    public var gridOpacity = GridSettings.Default.gridOpacity { didSet { write { $0.gridOpacity = gridOpacity } } }
    public var backgroundOpacity = GridSettings.Default.backgroundOpacity {
        didSet { write { $0.backgroundOpacity = backgroundOpacity } }
    }

    public var edgeMarginsEnabled = GridSettings.Default.edgeMarginsEnabled {
        didSet { write { $0.edgeMarginsEnabled = edgeMarginsEnabled } }
    }
    public var marginTop = GridSettings.Default.margin { didSet { write { $0.marginTop = marginTop } } }
    public var marginLeft = GridSettings.Default.margin { didSet { write { $0.marginLeft = marginLeft } } }
    public var marginBottom = GridSettings.Default.margin { didSet { write { $0.marginBottom = marginBottom } } }
    public var marginRight = GridSettings.Default.margin { didSet { write { $0.marginRight = marginRight } } }
    public var gapsEnabled = GridSettings.Default.gapsEnabled { didSet { write { $0.gapsEnabled = gapsEnabled } } }
    public var gapHorizontal = GridSettings.Default.margin { didSet { write { $0.gapHorizontal = gapHorizontal } } }
    public var gapVertical = GridSettings.Default.margin { didSet { write { $0.gapVertical = gapVertical } } }

    public var cyclesScreens = GridSettings.Default.cyclesScreens {
        didSet { write { $0.cyclesScreens = cyclesScreens } }
    }

    @ObservationIgnored private let settings: GridSettings
    /// Kept for as long as this lives — the screens are shown again and again.
    @ObservationIgnored private var watch: SettingsWatch?
    /// Set while the values are being read in, so reading writes nothing back.
    @ObservationIgnored private var isReading = false

    public init(settings: GridSettings) {
        self.settings = settings
        read()
        watch = settings.watchChanges { [weak self] in self?.read() }
    }

    private func write(_ change: (GridSettings) -> Void) {
        guard !isReading else { return }
        change(settings)
        // Shows what was kept — a margin past 200 is kept as 200.
        read()
    }

    /// Takes what is set — only what changed, so nothing is redrawn for nothing.
    private func read() {
        isReading = true
        defer { isReading = false }
        update(\.columns, to: settings.columns)
        update(\.rows, to: settings.rows)
        update(\.startsWithDefaultGrid, to: settings.startsWithDefaultGrid)
        update(\.keepsPanelOpen, to: settings.keepsPanelOpen)
        update(\.showsResizePreview, to: settings.showsResizePreview)
        update(\.gridOpacity, to: settings.gridOpacity)
        update(\.backgroundOpacity, to: settings.backgroundOpacity)
        update(\.edgeMarginsEnabled, to: settings.edgeMarginsEnabled)
        update(\.marginTop, to: settings.marginTop)
        update(\.marginLeft, to: settings.marginLeft)
        update(\.marginBottom, to: settings.marginBottom)
        update(\.marginRight, to: settings.marginRight)
        update(\.gapsEnabled, to: settings.gapsEnabled)
        update(\.gapHorizontal, to: settings.gapHorizontal)
        update(\.gapVertical, to: settings.gapVertical)
        update(\.cyclesScreens, to: settings.cyclesScreens)
    }

    private func update<Value: Equatable>(_ property: ReferenceWritableKeyPath<GridSettingsViewModel, Value>,
                                          to value: Value) {
        if self[keyPath: property] != value { self[keyPath: property] = value }
    }
}
