//
//  WindowManagerTilingRepository.swift
//  WaffleKit — DataLayer
//
//  macOS's window tiling, seen from outside: whether it tiles at a spot (this macOS, its
//  settings), and the preview it shows while a window is dragged — a window of the system's
//  WindowManager that comes up over the place it would tile to. Only that window's frame is
//  read: the window list gives no window names without the Screen Recording permission, and
//  none is asked for.
//

import AppKit
import CoreGraphics
import Domain

@MainActor
public final class WindowManagerTilingRepository: SystemTilingGateway {
    private static let windowManager = "com.apple.WindowManager"
    /// WindowManager's windows already up when the drag began.
    private var known: Set<CGWindowID> = []

    public init() {}

    public func tiles(at spot: ScreenSpot) -> Bool {
        // Tiling by dragging came with macOS 15; the two switches are System Settings ▸
        // Desktop & Dock ▸ Windows. When the deployment floor reaches macOS 15, delete this check.
        guard ProcessInfo.processInfo.isOperatingSystemAtLeast(
            OperatingSystemVersion(majorVersion: 15, minorVersion: 0, patchVersion: 0))
        else { return false }
        let key = spot == .top ? "EnableTopTilingByEdgeDrag" : "EnableTilingByEdgeDrag"
        return CFPreferencesCopyAppValue(key as CFString, Self.windowManager as CFString) as? Bool ?? true
    }

    /// ⌥ held makes macOS tile wherever the pointer is.
    public func tilesAnywhere() -> Bool {
        NSEvent.modifierFlags.contains(.option)
    }

    public func beginWatching() {
        known = Set(Self.windows().map(\.id))
    }

    public func preview() -> CGRect? {
        Self.windows().first { !known.contains($0.id) }?.frame
    }

    /// WindowManager's windows on screen at the normal window level.
    private static func windows() -> [(id: CGWindowID, frame: CGRect)] {
        guard let pid = NSRunningApplication.runningApplications(withBundleIdentifier: windowManager)
                .first?.processIdentifier,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]]
        else { return [] }
        return list.compactMap { info in
            guard info[kCGWindowOwnerPID as String] as? pid_t == pid,
                  info[kCGWindowLayer as String] as? Int == 0,
                  let id = info[kCGWindowNumber as String] as? CGWindowID,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary)
            else { return nil }
            return (id, frame)
        }
    }
}
