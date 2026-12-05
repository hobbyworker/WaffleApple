//
//  Windows.swift
//  WaffleKit — Domain / Entities
//
//  Another app's window as the use cases see it: a handle that means something only to the
//  gateway that gave it, its frame, and its app's icon as pixels.
//

import CoreGraphics

/// An opaque window handle — it means something only to the gateway that produced it.
public struct WindowHandle: Hashable, Sendable {
    public let processID: Int32
    public let token: Int

    public init(processID: Int32, token: Int) {
        self.processID = processID
        self.token = token
    }
}

public struct TargetWindow: Hashable, Sendable {
    public let handle: WindowHandle
    public let frame: CGRect

    public init(handle: WindowHandle, frame: CGRect) {
        self.handle = handle
        self.frame = frame
    }
}

/// An app's icon as pixels: RGBA, 8 bits each, premultiplied, in sRGB, top row first.
public struct AppIcon: Hashable, Sendable {
    public let width: Int
    public let height: Int
    public let pixels: [UInt8]

    public init(width: Int, height: Int, pixels: [UInt8]) {
        self.width = width
        self.height = height
        self.pixels = pixels
    }
}
