//
//  Licenses.swift
//  Waffle — Views / Settings
//
//  Builds the open-source licenses body from the per-package markdown files in
//  `Resources/Licenses/` — whatever the build bundles is picked up, nothing to keep
//  in sync. *Verbatim* English bodies only; the localized intro is in `LicensesSheet`.
//

import Foundation
import Presentation

enum Licenses {
    /// All bundled per-package license bodies, as `LicenseNotices` sets them out.
    static var markdown: String {
        let files = licenseFiles().map { ($0.lastPathComponent, try? String(contentsOf: $0, encoding: .utf8)) }
        return LicenseNotices.markdown(files.compactMap { name, text in text.map { (name: name, text: $0) } })
            ?? "(license files not found in bundle)"
    }

    /// Every bundled `Licenses-*.md`. The build may keep the `Licenses/` subdirectory
    /// or flatten it into Resources, so both are searched.
    private static func licenseFiles() -> [URL] {
        var byName: [String: URL] = [:]
        for subdir in ["Licenses", nil] {
            for url in Bundle.main.urls(forResourcesWithExtension: "md", subdirectory: subdir) ?? [] {
                let name = url.lastPathComponent
                if name.hasPrefix("Licenses-"), byName[name] == nil { byName[name] = url }
            }
        }
        return Array(byName.values)
    }
}
