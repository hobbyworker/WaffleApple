//
//  CornerPaletteController.swift
//  WaffleKit — Presentation / CornerPalette
//
//  Settings ▸ Corner at work: watches the mouse for a window dragged to a screen corner — or
//  the middle of the left, right or top edge — and held there, opens that spot's places as
//  a palette, and sends the window to the tile it is let go over — with Settings ▸ Margins,
//  like every Waffle placement.
//
//  It follows macOS's own tiling: where macOS tiles, the palette opens only once macOS shows
//  its tiling preview at a spot and the drag stays there — never before macOS, nor anywhere
//  macOS doesn't come — and letting go where macOS's preview shows is left to macOS. While
//  the palette is closed Waffle does nothing at all. The mouse is only watched, never taken —
//  the drag stays the window's own from start to finish.
//

import CoreGraphics
import Domain
import Foundation

/// The palette's windows as the controller drives them: AppKit's, or a stand-in in tests.
/// Frames are in the Domain's top-left global space (y down).
@MainActor
public protocol CornerPalettePresenter: AnyObject {
    /// Shows the palette window at `frame` — fading in unless motion is reduced. It only
    /// shows: it never takes the pointer or the keyboard.
    func show(at frame: CGRect)
    func hide()
    /// Where the window will land.
    func showPreview(_ frame: CGRect)
    func hidePreview()
}

@MainActor
public final class CornerPaletteController {
    /// What the palette shows.
    public let model = CornerPaletteModel()
    /// The palette's windows — the screen's, kept alive by the app.
    public weak var presenter: CornerPalettePresenter?

    private let palette: CornerPaletteUseCase
    /// Whether to preview where the window will land — Settings ▸ Grid's switch, for Corner too.
    private let grid: GridSettings
    private let feedback: FailureFeedback
    /// Told of each window the palette places.
    private let placements: PlacementNotice
    /// A clock that only goes forward, and a wait on it — the composition root's; the tests' own.
    private let now: () -> Duration
    private let sleep: @Sendable (Duration) async throws -> Void

    /// How long a spot has to hold — macOS's preview there, or where macOS doesn't tile, the
    /// pointer — before the palette opens.
    static let holdDelay: Duration = .milliseconds(300)
    /// How often a drag looks for macOS's preview. It comes up in its own time, often with
    /// the pointer already still, so no mouse event would tell.
    static let lookInterval: Duration = .milliseconds(50)
    /// The window server finishes the drag after the button comes up; placing in the same
    /// moment can be undone by it.
    static let placeDelay: Duration = .milliseconds(60)
    /// Wandering this far from the tiles closes the palette until the next rest.
    static let leaveDistance: CGFloat = 160
    /// How long a drag that began with no window found looks for one at the pointer before it means nothing here.
    static let seekTime: Duration = .milliseconds(500)

    private enum Phase {
        case idle
        /// The button is down; nothing asked about the window yet.
        case pressed(at: CGPoint)
        /// No window was found where the drag began; looked for at the pointer until `seekTime` from `since`.
        case seeking(since: Duration)
        /// Not dragging a window — the rest of this drag means nothing here.
        case ignoring
        /// Moving a window. `resting` is the spot a hold is being timed at, and since when.
        case dragging(resting: Rest?)
        case open(OpenPalette)
    }

    private struct Rest {
        let spot: ScreenSpot
        /// On the clock the controller is handed.
        let since: Duration
    }

    private struct OpenPalette {
        let spot: ScreenSpot
        let screen: DisplayScreen
        let items: [CornerPaletteItem]
        /// Top-left space, like the pointer.
        let tiles: [CGRect]
        let windowFrame: CGRect
    }

    private var phase = Phase.idle
    /// Looks at the drag every `lookInterval` while a window is being moved.
    private var watcher: Task<Void, Never>?
    /// Whether macOS showed its preview at the last look: no tile is chosen while it does.
    private var systemPreviewShows = false
    /// Whether the mouse is being watched — while the palette is switched on.
    private var watchesMouse = false
    private var settingsWatch: SettingsWatch?
    /// Where the palette's opening, closing and placing are written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    public init(palette: CornerPaletteUseCase, grid: GridSettings, feedback: FailureFeedback,
                placements: PlacementNotice, now: @escaping () -> Duration,
                sleep: @escaping @Sendable (Duration) async throws -> Void) {
        self.palette = palette
        self.grid = grid
        self.feedback = feedback
        self.placements = placements
        self.now = now
        self.sleep = sleep
    }

    /// Watches the mouse while the palette is switched on, and the switch itself.
    public func start() {
        settingsWatch = palette.watchSettings { [weak self] in self?.followSwitch() }
        followSwitch()
    }

    /// Never writes a setting — this answers their changes.
    private func followSwitch() {
        let on = palette.isEnabled
        if on, !watchesMouse {
            palette.watchMouse { [weak self] event in self?.handle(event) }
            watchesMouse = true
        } else if !on, watchesMouse {
            palette.stopWatchingMouse()
            watchesMouse = false
            reset()
        }
    }

    // MARK: - The drag

    private func handle(_ event: MouseButtonEvent) {
        switch event {
        case .pressed:
            reset()
            phase = .pressed(at: palette.pointer())
        case .dragged:
            dragged(to: palette.pointer())
        case .released:
            released()
        }
    }

    private func dragged(to point: CGPoint) {
        switch phase {
        case .idle, .ignoring:
            return
        case .pressed(let start):
            // Asked once it is a drag: a plain click asks nothing. Nothing found yet — the watcher looks again at the
            // pointer for a moment, every `lookInterval`.
            if !palette.dragBegan(pressedAt: start, pointer: point) {
                phase = .seeking(since: now())
                startWatching()
                return
            }
            phase = .dragging(resting: nil)
            startWatching()
        case .seeking, .dragging:
            return
        case .open(let open):
            if Self.distance(from: point, to: open.windowFrame) > Self.leaveDistance {
                closePalette(open.spot)
                phase = .dragging(resting: nil)
                return
            }
            hover(at: point, in: open)
        }
    }

    private func startWatching() {
        watcher?.cancel()
        let sleep = self.sleep
        watcher = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.look()
                try? await sleep(Self.lookInterval)
            }
        }
    }

    private func look() {
        switch phase {
        case .seeking(let since):
            if palette.findHeldWindow(at: palette.pointer()) {
                phase = .dragging(resting: nil)
            } else if now() - since >= Self.seekTime {
                phase = .ignoring
                stopWatching()
            }
        case .dragging(let resting):
            lookForSpot(resting: resting)
        case .open(let open):
            let pointer = palette.pointer()
            // macOS has gone on to another spot — or, where it doesn't tile, the pointer has:
            // follow it. This palette closes, and the new spot's opens once it holds. Its
            // preview going away instead is the pointer coming onto the tiles.
            if let found = palette.spot(at: pointer), found.spot != open.spot {
                closePalette(open.spot)
                phase = .dragging(resting: Rest(spot: found.spot, since: now()))
                return
            }
            let shows = palette.systemPreviewShows
            guard shows != systemPreviewShows else { return }
            systemPreviewShows = shows
            hover(at: pointer, in: open)
        default:
            break
        }
    }

    /// Times how long the drag holds at a spot that has a palette, and opens it once that is
    /// long enough. ⌥ makes macOS tile wherever the pointer is, so it opens nothing here.
    private func lookForSpot(resting: Rest?) {
        let pointer = palette.pointer()
        guard !palette.systemTilesAnywhere,
              let found = palette.spot(at: pointer),
              let items = palette.places(openingAt: found.spot)
        else {
            if resting != nil { phase = .dragging(resting: nil) }
            return
        }
        guard let resting, resting.spot == found.spot else {
            phase = .dragging(resting: Rest(spot: found.spot, since: now()))
            return
        }
        guard now() - resting.since >= Self.holdDelay else { return }
        // Only a drag moving its window opens it — and if not yet, time it again: the window may still get going.
        guard palette.carriesHeldWindow(into: found) else {
            phase = .dragging(resting: nil)
            return
        }
        openPalette(spot: found.spot, screen: found.screen, items: items, pointer: pointer)
    }

    private func released() {
        defer {
            stopWatching()
            palette.dragEnded()
            phase = .idle
        }
        guard case .open(let open) = phase else { return }
        let chosen = model.hovered.map { open.items[$0] }
        closePalette(open.spot, chose: chosen != nil)
        // Taken now: the next press may start another drag before the delay is up.
        guard let chosen, let window = palette.heldWindow else { return }
        let palette = self.palette
        let feedback = self.feedback
        let placements = self.placements
        let sleep = self.sleep
        let developerLog = self.developerLog
        Task { @MainActor in
            try? await sleep(Self.placeDelay)
            let report = palette.place(window, at: chosen, on: open.screen)
            developerLog? { [.placement(.corner, report)] }
            switch report.outcome {
            case .placed: placements.placed()
            case .failed: feedback.sayNo()
            case .noWindow: break
            }
        }
    }

    /// Back to nothing — a new press, or the palette switched off.
    private func reset() {
        stopWatching()
        if case .open(let open) = phase { closePalette(open.spot) }
        palette.dragEnded()
        phase = .idle
    }

    private func stopWatching() {
        watcher?.cancel()
        watcher = nil
        systemPreviewShows = false
    }

    // MARK: - The palette

    private func openPalette(spot: ScreenSpot, screen: DisplayScreen, items: [CornerPaletteItem],
                             pointer: CGPoint) {
        let tiles = CornerPaletteLayout.tileFrames(count: items.count, at: spot, pointer: pointer,
                                                   in: screen.workArea)
        let windowFrame = CornerPaletteLayout.windowFrame(for: tiles)
        phase = .open(OpenPalette(spot: spot, screen: screen, items: items, tiles: tiles,
                                  windowFrame: windowFrame))
        developerLog? { [.cornerOpened(PaletteSpot(spot))] }

        model.items = items.map(PalettePlace.init)
        model.tileFrames = tiles.map { $0.offsetBy(dx: -windowFrame.minX, dy: -windowFrame.minY) }
        model.hovered = nil
        systemPreviewShows = palette.systemPreviewShows
        model.workArea = screen.workArea.size
        presenter?.show(at: windowFrame)
    }

    /// The tile under the pointer — none while macOS shows its preview: there, letting go
    /// is macOS's, and two placements would fight over the window.
    private func hover(at point: CGPoint, in open: OpenPalette) {
        let index = systemPreviewShows ? nil
            : CornerPaletteLayout.tile(at: point, among: open.tiles, spot: open.spot, screen: open.screen.frame)
        guard index != model.hovered else { return }
        model.hovered = index
        guard let index, grid.showsResizePreview else {
            presenter?.hidePreview()
            return
        }
        presenter?.showPreview(palette.frame(for: open.items[index], on: open.screen))
    }

    /// `chose`: a place was chosen — the placement that follows says the rest.
    private func closePalette(_ spot: ScreenSpot, chose: Bool = false) {
        if !chose {
            developerLog? { [.cornerClosed(PaletteSpot(spot))] }
        }
        model.hovered = nil
        presenter?.hidePreview()
        presenter?.hide()
    }

    private static func distance(from point: CGPoint, to rect: CGRect) -> CGFloat {
        let dx = max(rect.minX - point.x, 0, point.x - rect.maxX)
        let dy = max(rect.minY - point.y, 0, point.y - rect.maxY)
        return (dx * dx + dy * dy).squareRoot()
    }
}
