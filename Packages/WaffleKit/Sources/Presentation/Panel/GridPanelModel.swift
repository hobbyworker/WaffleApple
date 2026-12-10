//
//  GridPanelModel.swift
//  WaffleKit — Presentation / Panel
//
//  What the grid panel shows: which window it's for, the grid, the grid size, and a notice at its foot.
//  `GridPanelController` sets it; the screen draws it, and writes back only what belongs
//  to a drag — the area being dragged out.
//

import CoreGraphics
import Domain
import Observation

@MainActor
@Observable
public final class GridPanelModel {
    public var grid = GridDimensions(columns: GridSettings.Default.columns, rows: GridSettings.Default.rows)
    public var selection: CellArea?
    /// The icon of the app whose window the panel will move, at the size the header shows it on the
    /// panel's screen. Nil: there is no window to arrange, or its app has no icon.
    public var targetIcon: AppIconImage?
    /// The name of that app, as the app gives it. Nil: no window, or an app that gives no name.
    public var targetName: String?
    /// The work area (menu bar and Dock excluded) the grid stands for. The grid takes
    /// its shape and `GridPicture` draws the cells into it at scale.
    public var workArea = CGSize(width: 1600, height: 1000)
    /// The margins placements keep — drawn into the grid at the same scale.
    public var margins = PlacementMargins.none
    /// Two REGIONS of the panel, not two layers: the grid's patch of surface and all
    /// the surface around it. Either can be the more transparent one. Applied inside
    /// the view — the window's alpha is the fade, nothing else.
    public var gridOpacity = GridSettings.Default.gridOpacity
    /// The header, the handle, and the surface behind and around them.
    public var backgroundOpacity = GridSettings.Default.backgroundOpacity
    /// Height ÷ width of `workArea`.
    public var screenAspect: CGFloat { workArea.height / max(workArea.width, 1) }
    /// Whether the columns/rows steppers are unfolded under the grid.
    public var showsGridControls = GridSettings.Default.showsGridControls
    /// Settings ▸ Grid's "Start the panel with this grid every time" is on: the
    /// grid can't be changed in the panel, and the folded controls say why.
    public var gridIsFixed = false
    /// The two panel switches the folded controls offer as well as Settings ▸ Grid.
    public var keepsPanelOpen = GridSettings.Default.keepsPanelOpen
    public var showsResizePreview = GridSettings.Default.showsResizePreview
    /// A notice from outside the repository sits at the panel's foot — from the opening it waited for
    /// until the panel closes or the notice is closed (`PanelNotice`).
    public var showsNotice = false

    public init() {}

    /// The grid's longer side, on every screen: it takes the target screen's shape but
    /// never its size.
    public static let gridLength: CGFloat = 360

    /// Fits the longer side to `gridLength` and keeps `aspect` (height ÷ width).
    /// Nothing is clamped: clamping squashes portrait screens.
    public static func gridSize(forAspect aspect: CGFloat) -> CGSize {
        guard aspect.isFinite, aspect > 0 else { return CGSize(width: gridLength, height: gridLength) }
        return aspect <= 1
            ? CGSize(width: gridLength, height: (gridLength * aspect).rounded())
            : CGSize(width: (gridLength / aspect).rounded(), height: gridLength)
    }
}
