//
//  LicenseNotices.swift
//  WaffleKit — Presentation
//
//  What the licenses page shows, and in what order. The screen reads the texts the app bundles and
//  hands them over by file name.
//

import Foundation

public enum LicenseNotices {
    /// The texts as one body: in file-name order, each without the space around it, empty ones left
    /// out, set apart by rules. Nil when there is none to show.
    public static func markdown(_ files: [(name: String, text: String)]) -> String? {
        let blocks = files
            .sorted { $0.name < $1.name }
            .map { $0.text.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return blocks.isEmpty ? nil : blocks.joined(separator: "\n\n---\n\n")
    }
}
