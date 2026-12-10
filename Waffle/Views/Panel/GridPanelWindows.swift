//
//  GridPanelWindows.swift
//  Waffle — Views / Panel
//
//  The grid panel's windows: the panel, and the preview of where the window will land.
//  `GridPanelController` decides what happens; this shows it — in AppKit's space, turned from the
//  top-left frames the controller gives (`AppKitSpace`). The gear opens Settings from here, and so
//  does a notice from outside the repository at the panel's foot.
//
//  A non-activating panel: it takes the keyboard without activating the app, so the
//  window in front stays the one being arranged.
//

import AppKit
import Presentation
import SwiftUI

final class GridPanelWindows: GridPanelPresenter {
    private let controller: GridPanelController
    private let interface: InterfaceSettingsViewModel
    private let settingsWindow: SettingsWindowOpener
    private let extraFeature: (any ExtraFeature)?
    private let host: (GridPanelView) -> NSView
    private var panel: GridPanel?
    private var preview: ResizePreviewWindow?
    /// Counts the panel's shows and hides. A fade-out orders the panel out only if it is still the last of
    /// them when it finishes — a panel shown again meanwhile stays.
    private var fades = 0

    /// - Parameters:
    ///   - extraFeature: a feature from outside this repository — its notice shows at the panel's foot.
    ///   - host: puts the panel's view in a view — the composition root's, which picks where the views in it
    ///     keep their own state.
    init(controller: GridPanelController, interface: InterfaceSettingsViewModel, settingsWindow: SettingsWindowOpener,
         extraFeature: (any ExtraFeature)?, host: @escaping (GridPanelView) -> NSView) {
        self.controller = controller
        self.interface = interface
        self.settingsWindow = settingsWindow
        self.extraFeature = extraFeature
        self.host = host
    }

    var isVisible: Bool { panel?.isVisible ?? false }

    func present(centredOn area: CGRect) {
        let panel = self.panel ?? makePanel()
        self.panel = panel
        fades += 1
        panel.appearance = interface.appearance.nsAppearance
        place(panel, centredOn: AppKitSpace.frame(area))

        // The window's alpha is the fade only. The two opacities live inside the view,
        // where the grid and the rest can differ.
        if Self.animates {
            panel.alphaValue = 0
            panel.makeKeyAndOrderFront(nil)
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        } else {
            panel.alphaValue = 1
            panel.makeKeyAndOrderFront(nil)
        }
    }

    func move(centredOn area: CGRect) {
        guard let panel else { return }
        place(panel, centredOn: AppKitSpace.frame(area))
        panel.invalidateShadow()
    }

    /// Sizes the panel to its content and centres it on `area`.
    private func place(_ panel: GridPanel, centredOn area: CGRect) {
        panel.layoutIfNeeded()
        let size = panel.contentView?.fittingSize ?? CGSize(width: 400, height: 320)
        panel.setFrame(CGRect(x: (area.midX - size.width / 2).rounded(),
                              y: (area.midY - size.height / 2).rounded(),
                              width: size.width, height: size.height),
                       display: true)
    }

    /// Fades the panel out and orders it out when the fade is done. Not on a timer of the fade's length: a busy
    /// moment can hold the fade back past it, and a panel that missed its turn stays up unseen — the next toggle
    /// then hides it instead of showing it.
    func dismiss() {
        guard let panel, panel.isVisible else { return }
        fades += 1
        guard Self.animates else {
            panel.orderOut(nil)
            return
        }
        let fade = fades
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.1
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                // Shown again in the meantime? Then it's no longer this fade's to hide.
                if self?.fades == fade { panel.orderOut(nil) }
            }
        })
    }

    func redrawShadow() {
        panel?.invalidateShadow()
    }

    func fitToContent() {
        fitPanelToContent(animated: Self.animates)
    }

    func fold(_ change: () -> Void) {
        let animated = Self.animates
        if animated {
            withAnimation(.easeInOut(duration: Self.foldDuration)) { change() }
        } else {
            change()
        }
        fitPanelToContent(animated: animated)
    }

    private static let foldDuration = 0.18

    /// The fades and the fold always animate; macOS's Reduce Motion is the only thing
    /// that turns them off.
    private static var animates: Bool { !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    private func fitPanelToContent(animated: Bool) {
        guard let panel, let content = panel.contentView else { return }
        content.layoutSubtreeIfNeeded()
        let size = content.fittingSize
        let old = panel.frame
        let frame = CGRect(x: (old.midX - size.width / 2).rounded(), y: old.maxY - size.height,
                           width: size.width, height: size.height)
        guard frame != old else { return }
        guard animated else {
            panel.setFrame(frame, display: true)
            panel.invalidateShadow()
            return
        }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = Self.foldDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(frame, display: true)
        }, completionHandler: {
            MainActor.assumeIsolated { panel.invalidateShadow() }
        })
    }

    /// Keeps key events coming while an area is being dragged out.
    ///
    /// While the mouse button is down on the panel, a key press reaches nothing — not
    /// `sendEvent`, not a local monitor, not the app in front (SwiftUI's drag runs
    /// through AppKit's gesture recognizers). Asking AppKit for key events during the
    /// drag brings them back; it dequeues nothing. Without this, Esc mid-drag is lost
    /// and letting go places the window.
    private static func keepKeyEventsComing() {
        _ = NSApp.nextEvent(matching: .keyDown, until: .distantPast, inMode: .eventTracking, dequeue: false)
    }

    private func makePanel() -> GridPanel {
        let actions = GridPanelView.Actions(
            dragStarted: { [weak controller] in controller?.dragStarted() },
            selectionChanged: { [weak controller] in controller?.selectionChanged($0) },
            commit: { [weak controller] in controller?.commit($0) },
            gridChanged: { [weak controller] in controller?.gridChanged($0) },
            toggleGridControls: { [weak controller] in controller?.toggleGridControls() },
            keepsPanelOpenChanged: { [weak controller] in controller?.setKeepsPanelOpen($0) },
            showsResizePreviewChanged: { [weak controller] in controller?.setShowsResizePreview($0) },
            openSettings: { [weak controller] in controller?.openSettings() },
            close: { [weak controller] in controller?.dismiss() },
            closeNotice: { [weak controller] in controller?.closeNotice() },
            openPane: { [weak controller] in controller?.openPane($0) },
            beforeDragStep: { Self.keepKeyEventsComing() })
        let panel = GridPanel(content: host(GridPanelView(model: controller.model, actions: actions,
                                                          extraFeature: extraFeature)))
        // What a key does in the panel — Esc, a panel-only layout shortcut — is the controller's.
        panel.keyHandler = { [weak controller] event in
            controller?.keyPressed(keyCode: Int(event.keyCode), modifierFlags: event.modifierFlags.rawValue) ?? false
        }
        // Losing the keyboard means the user moved on, unless the panel is kept open.
        panel.onResignKey = { [weak controller] in controller?.lostKeyboard() }
        return panel
    }

    func showSettings() {
        settingsWindow.show()
    }

    func showSettings(on pane: String) {
        settingsWindow.show(pane: pane)
    }

    func showPreview(_ frame: CGRect) {
        let preview = self.preview ?? ResizePreviewWindow()
        self.preview = preview
        preview.setFrame(AppKitSpace.frame(frame), display: true)
        if !preview.isVisible {
            preview.alphaValue = Self.animates ? 0 : 1
            preview.orderFront(nil)
            if Self.animates {
                NSAnimationContext.runAnimationGroup { context in
                    context.duration = 0.08
                    preview.animator().alphaValue = 1
                }
            }
        }
    }

    func hidePreview() {
        preview?.orderOut(nil)
    }
}

/// The panel's content. A press on the panel while another window is key goes straight to the
/// grid: without it the press only makes the panel key, and the first drag after bringing
/// another window forward — the panel kept open — does nothing.
final class PanelHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// Borderless, non-activating, above ordinary windows and the preview on every Space,
/// full-screen apps included.
final class GridPanel: NSPanel {
    var keyHandler: ((NSEvent) -> Bool)?
    var onResignKey: (() -> Void)?

    init(content: NSView) {
        super.init(contentRect: CGRect(x: 0, y: 0, width: 400, height: 320),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: true)
        contentView = content
        isFloatingPanel = true
        level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isMovableByWindowBackground = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
    }

    // Borderless windows refuse key status by default; the panel needs it for Esc and
    // panel-only shortcuts. It never becomes main.
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    /// Keys go to the controller before any view sees them: the grid takes no keyboard
    /// focus and would swallow Esc.
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, keyHandler?(event) == true { return }
        super.sendEvent(event)
    }

    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}

/// Where the window will land. Ignores the mouse so the drag underneath carries on.
final class ResizePreviewWindow: NSPanel {
    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: true)
        contentView = NSHostingView(rootView: PreviewShape())
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    private struct PreviewShape: View {
        var body: some View {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.accentColor.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.accentColor, lineWidth: 2)
                )
                .padding(2)
        }
    }
}
