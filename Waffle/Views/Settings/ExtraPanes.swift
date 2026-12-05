//
//  ExtraPanes.swift
//  Waffle — Views / Settings
//
//  Settings panes that are not part of this repository. Which provider a build has is decided when
//  it is compiled — `BrandComposition` — and the composition root hands it to the screens; a
//  checkout without one simply has fewer panes. What such a pane remembers goes through the
//  screens' contract `ExtraPaneSettings`, which the composition root connects to the data layer.
//

import Foundation
import SwiftUI

/// One pane from outside the repository. Its title arrives already localized —
/// the provider owns its own string table.
struct ExtraPane: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let color: Color
    let content: () -> AnyView
}

/// Where a pane from outside the repository keeps its own values — the app's settings, under the
/// keys its provider lists (`keptKeys`). The composition root connects it to the data layer, which
/// opens only those, never the app's own. Missing means "as at first".
protocol ExtraPaneSettings: AnyObject {
    func string(forKey key: String) -> String?
    func setString(_ value: String, forKey key: String)
    func bool(forKey key: String) -> Bool?
    func setBool(_ value: Bool, forKey key: String)
    func int(forKey key: String) -> Int?
    func setInt(_ value: Int, forKey key: String)
    func removeValue(forKey key: String)
}

/// What a pane from outside the repository is told about the app it is in.
struct ExtraPaneContext {
    /// The app's name in the language it runs in.
    let appName: String
    /// The app's name as its bundle gives it before any language's — nil when it gives none.
    let baseName: String?
    /// The site's home page in that language, as it is shared — nil when the build names no site.
    let sharedHomePage: URL?
    /// Where the pane keeps what it remembers.
    let settings: any ExtraPaneSettings
}

protocol ExtraPaneProvider {
    static func panes(in context: ExtraPaneContext) -> [ExtraPane]
    /// Every key these panes keep a value under — the settings contract opens these and no other.
    nonisolated static var keptKeys: [String] { get }
    /// String keys of these panes that the settings export carries.
    nonisolated static var archivedStringKeys: [String] { get }
}

/// The panes from outside this repository that the build has — none when it has no provider.
struct ExtraPanes {
    private let provider: (any ExtraPaneProvider.Type)?
    private let settings: any ExtraPaneSettings
    private let baseName: String?

    init(provider: (any ExtraPaneProvider.Type)?, settings: any ExtraPaneSettings, baseName: String?) {
        self.provider = provider
        self.settings = settings
        self.baseName = baseName
    }

    func panes(appName: String, sharedHomePage: URL?) -> [ExtraPane] {
        provider?.panes(in: ExtraPaneContext(appName: appName, baseName: baseName, sharedHomePage: sharedHomePage,
                                             settings: settings)) ?? []
    }

    var archivedStringKeys: [String] { provider?.archivedStringKeys ?? [] }
}
