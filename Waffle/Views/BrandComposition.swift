//
//  BrandComposition.swift
//  Waffle — Views
//
//  What the build adds from outside this repository: here, nothing — no Settings panes and no
//  feature. A build that has some compiles its own `BrandComposition` in place of this file; the
//  composition root hands what it names to the screens.
//

enum BrandComposition {
    static var extraPaneProvider: (any ExtraPaneProvider.Type)? { nil }
    static var extraFeature: (any ExtraFeature.Type)? { nil }
}
