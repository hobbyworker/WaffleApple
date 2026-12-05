//
//  GlobalMouseWatcher.swift
//  WaffleKit — DataLayer
//
//  `MouseWatcher` over AppKit's global event monitor: the left button's events in other
//  apps, read and passed on — never held, so the drag stays the window's own. A global
//  monitor of mouse events needs no permission of its own.
//

import AppKit
import Domain

@MainActor
public final class GlobalMouseWatcher: MouseWatcher {
    private var monitor: Any?

    public init() {}

    public func watch(_ event: @escaping @MainActor (MouseButtonEvent) -> Void) {
        stopWatching()
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]) {
            received in
            let type = received.type
            MainActor.assumeIsolated {
                switch type {
                case .leftMouseDown: event(.pressed)
                case .leftMouseDragged: event(.dragged)
                case .leftMouseUp: event(.released)
                default: break
                }
            }
        }
    }

    public func stopWatching() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }
}
