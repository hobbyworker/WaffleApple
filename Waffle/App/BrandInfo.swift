//
//  BrandInfo.swift
//  Waffle — App
//
//  The values that say whose app this is. They come from the build settings
//  (Signing.xcconfig ▸ BRAND_*) through Info.plist; the source carries none.
//  Each may be empty, and the UI leaves out whatever depends on a missing one.
//

import Foundation

nonisolated enum BrandInfo {
    /// Empty when the build names no site.
    static var siteURL: String { string("BrandSiteURL") }
    /// Empty when the build shows no copyright line.
    static var copyright: String { string("BrandCopyright") }

    private static func string(_ key: String) -> String {
        (Bundle.main.object(forInfoDictionaryKey: key) as? String)?
            .trimmingCharacters(in: .whitespaces) ?? ""
    }
}
