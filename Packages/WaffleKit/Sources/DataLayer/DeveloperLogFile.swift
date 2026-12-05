//
//  DeveloperLogFile.swift
//  WaffleKit — DataLayer
//
//  The developer log as a JSON-Lines file in Application Support, and the plain-text copy the user saves.
//

import Domain
import Foundation

/// `DeveloperLogStore` as a JSON-Lines file, `~/Library/Application Support/<folder>/developer-log.jsonl` — the folder
/// named by the composition root (the bundle identifier), created on first use.
@MainActor
public final class DeveloperLogFile: DeveloperLogStore {
    /// `nil` when the support directory can't be resolved — then nothing is kept between launches.
    private let url: URL?
    /// The time zone a saved copy tells each line's time in.
    private let timeZone: TimeZone
    /// What a saved copy's first line names.
    private let heading: DeveloperLogCopyHeading

    /// A log kept at `fileURL` — a test's temporary file.
    init(fileURL: URL, timeZone: TimeZone, heading: DeveloperLogCopyHeading) {
        url = fileURL
        self.timeZone = timeZone
        self.heading = heading
    }

    /// - Parameters:
    ///   - folder: the folder in Application Support the log is kept in — the app's own.
    ///   - timeZone: the user's, which a saved copy tells each line's time in.
    ///   - heading: the build and the system, which a saved copy names first.
    public init(folder: String, timeZone: TimeZone, heading: DeveloperLogCopyHeading) {
        self.timeZone = timeZone
        self.heading = heading
        let fileManager = FileManager.default
        if !folder.isEmpty,
           let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let directory = support.appendingPathComponent(folder, isDirectory: true)
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            url = directory.appendingPathComponent("developer-log.jsonl")
        } else {
            url = nil
        }
    }

    /// Missing file (first run): nothing. A malformed line — a partial write left by a crash — is skipped: losing
    /// one line beats losing the history. A file that can't be read (no permission) shows as nothing too, and nothing is
    /// lost: `append` reads the file again before it writes and writes nothing when it can't.
    public func load() -> [DeveloperLogEntry] {
        guard let url,
              let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        var entries: [DeveloperLogEntry] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: true) {
            guard let record = try? decoder.decode(DeveloperLogRecord.self, from: Data(line.utf8)) else { continue }
            entries.append(record.entry)
        }
        return entries
    }

    /// One write for the whole batch. Past `limit` lines the file is written again with the latest `limit` only;
    /// below it the batch goes at the end. A file that is there but can't be read isn't written over: the batch is
    /// dropped — the window still has it.
    public func append(_ entries: [DeveloperLogEntry], keepingLast limit: Int) {
        guard let url, !entries.isEmpty else { return }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        var lines: [Data] = []
        for entry in entries {
            guard var json = try? encoder.encode(DeveloperLogRecord(entry)) else { continue }
            json.append(0x0A)
            lines.append(json)
        }
        guard !lines.isEmpty else { return }

        let kept: Data
        do {
            kept = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            kept = Data()
        } catch {
            return
        }
        if kept.lineCount + lines.count <= limit {
            appendAtEnd(lines.reduce(into: Data()) { $0.append($1) }, to: url)
        } else {
            var latest = kept.lastLines(max(0, limit - lines.count))
            for line in lines.suffix(limit) {
                latest.append(line)
            }
            try? latest.write(to: url, options: .atomic)
        }
    }

    private func appendAtEnd(_ lines: Data, to url: URL) {
        if FileManager.default.fileExists(atPath: url.path) {
            guard let handle = try? FileHandle(forWritingTo: url) else { return }
            defer { try? handle.close() }
            do {
                try handle.seekToEnd()
                try handle.write(contentsOf: lines)
            } catch {
                // Disk full, permissions revoked — the line is dropped rather than crashing; the window still has it.
            }
        } else {
            try? lines.write(to: url, options: .atomic)
        }
    }

    public func clear() {
        if let url {
            try? FileManager.default.removeItem(at: url)
        }
    }

    /// A saved copy is plain text.
    public var copyFileExtension: String {
        "txt"
    }

    /// Plain UTF-8 text, written in one piece: first the heading (`DeveloperLogCopyHeading.line`), then a line per
    /// entry — its time as `yyyy-MM-dd HH:mm:ss` in the user's time zone, two spaces, the message — each ending in a
    /// line break.
    public func saveCopy(_ entries: [DeveloperLogEntry], to url: URL) throws(FileWriteFailure) {
        let time = Date.VerbatimFormatStyle(
            format: """
            \(year: .padded(4))-\(month: .twoDigits)-\(day: .twoDigits) \
            \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits):\(second: .twoDigits)
            """,
            locale: Locale(identifier: "en_US_POSIX"), timeZone: timeZone, calendar: Calendar(identifier: .gregorian))
        let text = heading.line + "\n" + entries.map { "\($0.timestamp.formatted(time))  \($0.message)\n" }.joined()
        do {
            try Data(text.utf8).write(to: url, options: .atomic)
        } catch {
            throw UserChosenFiles.failure(error)
        }
    }
}

/// What a saved copy's first line names: the build that kept the log and the system it ran on, so a copy sent with a
/// report says which edition and version it came from.
public struct DeveloperLogCopyHeading: Sendable {
    let app: String
    let version: String
    let build: String
    let bundleIdentifier: String
    let system: OperatingSystemVersion

    /// - Parameters:
    ///   - app: the app's own name, the same in every language.
    ///   - version: the marketing version; empty when the bundle names none.
    ///   - build: the build number; empty when the bundle names none.
    ///   - bundleIdentifier: which edition of the app this is.
    ///   - system: the macOS the app runs on.
    public init(app: String, version: String, build: String, bundleIdentifier: String,
                system: OperatingSystemVersion) {
        self.app = app
        self.version = version
        self.build = build
        self.bundleIdentifier = bundleIdentifier
        self.system = system
    }

    /// `Waffle 1.0.0 (2) · me.example.Waffle · macOS 27.2.1` — a part the bundle doesn't name is left out, and so is
    /// a patch version of 0.
    var line: String {
        let name = [app, version, build.isEmpty ? "" : "(\(build))"].filter { !$0.isEmpty }.joined(separator: " ")
        var macOS = "macOS \(system.majorVersion).\(system.minorVersion)"
        if system.patchVersion > 0 {
            macOS += ".\(system.patchVersion)"
        }
        return [name, bundleIdentifier, macOS].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// One line as the file keeps it: the time and the message.
private struct DeveloperLogRecord: Codable {
    let timestamp: Date
    let message: String

    init(_ entry: DeveloperLogEntry) {
        timestamp = entry.timestamp
        message = entry.message
    }

    var entry: DeveloperLogEntry {
        DeveloperLogEntry(timestamp: timestamp, message: message)
    }
}

private extension Data {
    /// How many lines end in a line break — the file's lines; a partial last line left by a crash isn't counted.
    var lineCount: Int {
        withUnsafeBytes { bytes in
            var count = 0
            for byte in bytes where byte == 0x0A {
                count += 1
            }
            return count
        }
    }

    /// The last `count` lines that end in a line break, each with its break. A partial last line is left out.
    func lastLines(_ count: Int) -> Data {
        guard count > 0, let lastBreak = lastIndex(of: 0x0A) else { return Data() }
        let end = index(after: lastBreak)
        var found = 0
        var position = lastBreak
        while position > startIndex {
            let before = index(before: position)
            if self[before] == 0x0A {
                found += 1
                if found == count {
                    return Data(self[position..<end])
                }
            }
            position = before
        }
        return Data(self[startIndex..<end])
    }
}
