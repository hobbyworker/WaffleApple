//
//  PanelNotice.swift
//  WaffleKit — Presentation / Panel
//
//  Each window that goes where it was asked — whichever way: the grid panel, a layout shortcut,
//  Corner — is told to what came from outside this repository, and its answer may be a notice for
//  the grid panel. The notice waits for the panel's next opening and sits at its foot while that
//  opening lasts: it is over when the panel closes or the notice is closed. One still waiting when
//  the app quits is gone, and so is one no longer wanted when the panel opens (its switch turned off
//  in the meantime). What the notice says, and when one is due, are not the app's — the screens
//  pass them on (`PanelNoticeSource`).
//

/// A window went where it was asked — whichever way.
@MainActor
public protocol PlacementNotice: AnyObject {
    func placed()
}

/// What hears of each window placed from outside this repository — the screens pass it on. Its
/// answer is whether that brings a notice for the grid panel.
@MainActor
public protocol PanelNoticeSource: AnyObject {
    /// A window went where it was asked. True when that brings a notice for the panel.
    func placed() -> Bool
    /// The panel opens with a notice waiting: false when it is no longer wanted — it is dropped.
    func stillWanted() -> Bool
}

/// The grid panel's notice: brought by a window placed, it waits for the panel to open.
@MainActor
public final class PanelNotice: PlacementNotice {
    private let source: PanelNoticeSource
    /// A notice was brought, and the panel hasn't opened since.
    private var waits = false

    public init(source: PanelNoticeSource) {
        self.source = source
    }

    public func placed() {
        if source.placed() { waits = true }
    }

    /// The panel opens: true when a notice was waiting and is still wanted — it is this opening's now.
    /// Either way it waits no more.
    func take() -> Bool {
        defer { waits = false }
        return waits && source.stillWanted()
    }
}
