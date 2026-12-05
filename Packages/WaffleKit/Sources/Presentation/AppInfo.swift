//
//  AppInfo.swift
//  WaffleKit — Presentation
//
//  What the app says about itself: its name, its version, the brand's copyright line and the
//  site's pages in the language the app runs in. The app reads them once, from its bundle and its
//  build settings; the screens only show them.
//

import Foundation

public struct AppInfo: Sendable {
    /// What stands for a version or a build the bundle doesn't give.
    public static let unknown = "—"

    /// The name in the language the app runs in.
    public let name: String
    public let version: String
    public let build: String
    /// Empty when the build shows no copyright line.
    public let copyright: String
    /// nil when the build names no site.
    public let homePage: URL?
    /// The home page as it is shared. The site's pages all end in `/` — the address it publishes —
    /// but a home page is written as the bare domain, so the English root drops it; a language's
    /// page (`/ko/`) keeps it.
    public let sharedHomePage: URL?
    public let supportPage: URL?
    public let privacyPolicy: URL?

    /// `names`: what the bundle calls the app, the one to show first — the first given is the name.
    /// `version` · `build` nil: the bundle gives none. `site` empty: the build names no site.
    /// `language`: the one the app runs in.
    public init(names: [String?], version: String?, build: String?, copyright: String, site: String,
                language: String?) {
        name = names.lazy.compactMap { $0 }.first ?? ""
        self.version = version ?? Self.unknown
        self.build = build ?? Self.unknown
        self.copyright = copyright
        homePage = Sites.url(path: "/", language: language, host: site)
        sharedHomePage = homePage.flatMap { home in
            home.path == "/" ? URL(string: String(home.absoluteString.dropLast())) : home
        }
        supportPage = Sites.url(path: "/support/", language: language, host: site)
        privacyPolicy = Sites.url(path: "/privacy/", language: language, host: site)
    }
}
