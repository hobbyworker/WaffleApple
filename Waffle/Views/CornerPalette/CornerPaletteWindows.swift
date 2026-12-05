//
//  CornerPaletteWindows.swift
//  Waffle — Views / CornerPalette
//
//  The palette's windows: the palette, and the preview of where the window will land.
//  `CornerPaletteController` decides what happens; this shows it — in AppKit's space, turned from
//  the top-left frames the controller gives (`AppKitSpace`).
//

import AppKit
import Presentation
import SwiftUI

final class CornerPaletteWindows: CornerPalettePresenter {
    private let model: CornerPaletteModel
    private let interface: InterfaceSettingsViewModel
    private var panel: CornerPalettePanel?
    private var preview: ResizePreviewWindow?

    init(model: CornerPaletteModel, interface: InterfaceSettingsViewModel) {
        self.model = model
        self.interface = interface
    }

    func show(at frame: CGRect) {
        let panel = self.panel ?? CornerPalettePanel(content: NSHostingView(rootView: CornerPaletteView(model: model)))
        self.panel = panel
        panel.appearance = interface.appearance.nsAppearance
        panel.setFrame(AppKitSpace.frame(frame), display: true)
        if Self.animates {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        } else {
            panel.alphaValue = 1
            panel.orderFrontRegardless()
        }
    }

    func hide() {
        panel?.orderOut(nil)
    }

    func showPreview(_ frame: CGRect) {
        let preview = self.preview ?? ResizePreviewWindow()
        self.preview = preview
        preview.setFrame(AppKitSpace.frame(frame), display: true)
        preview.alphaValue = 1
        preview.orderFrontRegardless()
    }

    func hidePreview() {
        preview?.orderOut(nil)
    }

    private static var animates: Bool { !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
}

/// Borderless, non-activating, ignoring the mouse: it only shows. Above the window being
/// dragged and the preview, on every Space.
final class CornerPalettePanel: NSPanel {
    init(content: NSView) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: true)
        contentView = content
        level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        ignoresMouseEvents = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
