//
//  Sites.swift
//  WaffleKit — Presentation
//
//  Website URLs the UI links to, in the UI language. English is the base at the root;
//  another published language gets a `/<code>` segment, lowercased — the published paths
//  are lowercase and the host is case-sensitive. Paths end in `/`. The build's site and the
//  language it runs in are the app's to give (`AppInfo`).
//

import Foundation

public enum Sites {
    /// Languages **the site** publishes, in catalog casing (matched against
    /// `preferredLocalizations`). English is the site's default and has no prefix,
    /// so it is not listed here.
    ///
    /// ⚠️ A language listed here but not published is a 404 — GitHub Pages has no
    /// server-side redirect. Add one here only once the site actually builds pages
    /// for it. The reverse is safe: a language the app has and the site doesn't
    /// simply lands on English.
    ///
    /// The URL takes the lowercased form (`zh-Hans` → `/zh-hans/`), which is what
    /// the site publishes — except where `siteSegments` names another.
    private static let siteLanguages: Set<String> = [
        "ko", "ja", "zh-Hans", "zh-Hant", "es", "es-419", "pt-PT", "pt-BR", "fr", "de",
        "it", "nl", "pl", "ru", "sv", "tr", "id", "vi", "th", "hi", "ar",
    ]

    /// The site's path for a language that isn't its code lowercased: the site publishes
    /// Portugal's Portuguese as plain `pt` (Brazil's is `pt-br`), so `pt-PT` would be a 404.
    private static let siteSegments: [String: String] = ["pt-PT": "pt"]

    /// nil when the build names no site (`host` empty).
    public static func url(path: String, language: String?, host: String) -> URL? {
        guard !host.isEmpty else { return nil }
        let prefix = language.flatMap { code in
            siteLanguages.contains(code) ? "/" + (siteSegments[code] ?? code.lowercased()) : nil
        } ?? ""
        return URL(string: host + prefix + path)
    }
}
