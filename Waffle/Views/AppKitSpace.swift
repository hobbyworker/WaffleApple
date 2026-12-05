//
//  AppKitSpace.swift
//  Waffle — Views
//
//  Presentation hands out frames in the top-left global space the window positions come in (y
//  down). AppKit's windows take bottom-left (y up) from the primary display's corner. The screens
//  read that display's height; the flip is Presentation's (`AppKitFrame`, the Domain's rule).
//

import AppKit
import Presentation

enum AppKitSpace {
    static func frame(_ rect: CGRect) -> CGRect {
        AppKitFrame.of(rect, primaryHeight: NSScreen.screens.first?.frame.maxY ?? 0)
    }
}
