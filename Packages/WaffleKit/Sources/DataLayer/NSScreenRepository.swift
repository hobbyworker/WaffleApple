//
//  NSScreenRepository.swift
//  WaffleKit — DataLayer
//
//  `ScreenGateway` over NSScreen. AppKit reports screens bottom-left with y up and the
//  Domain works top-left with y down, so every rectangle and the pointer are flipped on the way
//  out — with the Domain's `ScreenSpace`, the one flip the screens use too.
//

import AppKit
import Domain

@MainActor
public final class NSScreenRepository: ScreenGateway {
    public init() {}

    public func screens() -> [DisplayScreen] {
        Self.displayScreens()
    }

    /// The screens as the Domain knows them — in window space, top-left with y down.
    static func displayScreens() -> [DisplayScreen] {
        let height = primaryHeight
        return NSScreen.screens.map { screen in
            DisplayScreen(id: screen.displayID,
                          frame: ScreenSpace.flipped(screen.frame, primaryHeight: height),
                          workArea: ScreenSpace.flipped(screen.visibleFrame, primaryHeight: height),
                          scale: screen.backingScaleFactor)
        }
    }

    public func pointerLocation() -> CGPoint {
        ScreenSpace.flipped(NSEvent.mouseLocation, primaryHeight: Self.primaryHeight)
    }

    /// Height of the primary display — `NSScreen.screens[0]`, the one whose bottom-left corner is
    /// AppKit's origin.
    static var primaryHeight: CGFloat {
        NSScreen.screens.first?.frame.maxY ?? 0
    }
}

extension NSScreen {
    /// The `CGDirectDisplayID` — the identity `DisplayScreen.id` carries.
    var displayID: UInt32 {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }
}
