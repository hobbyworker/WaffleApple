//
//  DeveloperLog.swift
//  WaffleKit — Presentation
//
//  The developer log: lines the app writes while developer mode is on, as values the screens word, and the log the
//  log window shows.
//

import CoreGraphics
import Domain
import Foundation
import Observation

/// How the app started this time.
public enum LaunchKind: Sendable {
    case normal
    /// Opened at login by the system.
    case atLogin
    /// A new copy a relaunch started — after the language changed, an import or a reset.
    case relaunched

    /// How a launch started, from what the app can see of it as it finishes launching. A relaunch hands the new copy its
    /// argument. An app a person opens is handling an open event then, and one run straight from its executable an event
    /// too; a login item (`SMAppService`) gets none — so a launch with none counts as one at login while the login item
    /// is on. The older login items marked their open event instead.
    public static func of(isRelaunch: Bool, openEvent: LaunchOpenEvent, launchesAtLogin: Bool) -> LaunchKind {
        if isRelaunch { return .relaunched }
        switch openEvent {
        case .absent: return launchesAtLogin ? .atLogin : .normal
        case .openApplication(let markedAsLoginItem): return markedAsLoginItem ? .atLogin : .normal
        case .other: return .normal
        }
    }
}

/// Where a placement came from.
public enum PlacementSource: Sendable {
    case gridPanel, layoutShortcut, corner
}

/// Why the app starts a new copy of itself. A reset relaunches too, but turns developer mode off: nothing after it is
/// kept.
public enum RelaunchReason: Sendable {
    case language, importedSettings
}

/// A kept list that couldn't be read whole, put aside before it was written over.
public enum KeptList: Equatable, Sendable {
    case layouts
    case cornerPlaces(PaletteSpot)
}

/// A placement's numbers, written the same in every language — points, a rectangle as `x,y width×height`, a grid as
/// `columns×rows`, its area as `column,row columns×rows` counted from 0. nil where there was nothing to tell.
public struct PlacementFacts: Equatable, Sendable {
    /// The window's app, as the app names itself.
    public let app: String?
    public let grid: String
    public let area: String
    /// The work area of the screen the area stands on.
    public let screen: String?
    /// Where the window was, where it was sent, and where it ended up.
    public let from: String?
    public let to: String?
    public let took: String?
}

extension PlacementFacts {
    init(_ report: PlacementReport) {
        app = report.appName
        grid = "\(report.grid.columns)×\(report.grid.rows)"
        area = "\(report.area.column),\(report.area.row) \(report.area.columnSpan)×\(report.area.rowSpan)"
        screen = report.workArea.map(Self.written)
        from = report.from.map(Self.written)
        to = report.to.map(Self.written)
        took = if case .placed(let frame) = report.outcome { Self.written(frame) } else { nil }
    }

    /// `x,y width×height`.
    static func written(_ rect: CGRect) -> String {
        "\(written(rect.minX)),\(written(rect.minY)) \(written(rect.width))×\(written(rect.height))"
    }

    /// A whole number as it is, a fraction to one place — the same digits whatever the language.
    static func written(_ value: CGFloat) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", Double(value))
    }
}

/// A line of the developer log, as values. Whoever has something to say hands one over; the screens word it.
/// The log tells what the app did and what didn't go through — it names the app whose window was moved, never a
/// window's title, a layout's name, a file's path or a key typed.
public enum DeveloperLogLine: Equatable, Sendable {
    /// The app started — how, and its version.
    case started(LaunchKind, version: String)
    case placed(PlacementSource, PlacementFacts)
    case noWindow(PlacementSource)
    /// The window wouldn't go where it was sent.
    case notPlaced(PlacementSource, PlacementFacts)
    /// The Accessibility permission isn't given, and the window asking for it is shown.
    case permissionWindowShown
    case permissionChanged(granted: Bool)
    case cornerOpened(PaletteSpot)
    /// Closed without a place chosen.
    case cornerClosed(PaletteSpot)
    case keptAside(KeptList)
    case settingsExported(AppSettingsViewModel.SettingsFileOutcome)
    case settingsImported(AppSettingsViewModel.SettingsFileOutcome)
    case settingsReset
    case relaunching(RelaunchReason)
    /// The new copy couldn't be started — the system's error, its domain and code. This copy keeps running.
    case relaunchFailed(domain: String, code: Int)

    /// A placement as the Domain reported it.
    static func placement(_ source: PlacementSource, _ report: PlacementReport) -> DeveloperLogLine {
        switch report.outcome {
        case .placed: .placed(source, PlacementFacts(report))
        case .noWindow: .noWindow(source)
        case .failed: .notPlaced(source, PlacementFacts(report))
        }
    }
}

/// Where a view model writes its developer-log lines. Set by the composition root; nil writes nothing. The lines are
/// made only while developer mode is on.
public typealias DeveloperLogWriter = @MainActor (_ lines: () -> [DeveloperLogLine]) -> Void

/// One line the log window shows.
public struct DeveloperLogRow: Identifiable, Sendable {
    /// Identifies the row while the app runs — not kept, so every load and every new line gets a fresh one.
    public let id: UUID
    public let timestamp: Date
    public let message: String

    init(_ entry: DeveloperLogEntry, id: UUID) {
        self.id = id
        timestamp = entry.timestamp
        message = entry.message
    }
}

/// The log window as the developer log drives it.
@MainActor
public protocol LogWindowPresenter: AnyObject {
    /// Closes it, if it is up.
    func close()
}

/// The developer log: the lines the app writes while developer mode is on, kept between launches through the Domain's
/// `DeveloperLogBook` — the latest `capacity` of them. The log window reads `rows`; whoever has something to say
/// appends lines.
@MainActor
@Observable
public final class DeveloperLog {
    public private(set) var rows: [DeveloperLogRow]

    /// Developer mode: lines are kept while it is on. Turning it off deletes them and closes the log window — it opens
    /// only from the developer pane, so with the mode off it would be left with no way back.
    public var isRecording: Bool {
        didSet {
            guard isRecording != oldValue else { return }
            book.setRecording(isRecording)
            if !isRecording {
                rows.removeAll()
                window?.close()
            }
        }
    }

    /// The log window. Set by the composition root.
    @ObservationIgnored public weak var window: LogWindowPresenter?

    @ObservationIgnored private let book: DeveloperLogBook
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let timeZone: TimeZone
    @ObservationIgnored private let newID: () -> UUID
    @ObservationIgnored private let locale: Locale
    @ObservationIgnored private let words: @MainActor (DeveloperLogLine) -> String

    /// - Parameters:
    ///   - newID: each row's identity — handed in, like the clock.
    ///   - timeZone: the user's, which a saved copy's suggested name tells the time in.
    ///   - locale: the user's language, which the search matches text by.
    ///   - words: how a line reads — the screens' wording.
    public init(book: DeveloperLogBook, now: @escaping () -> Date, timeZone: TimeZone, newID: @escaping () -> UUID,
                locale: Locale, words: @escaping @MainActor (DeveloperLogLine) -> String) {
        self.book = book
        self.now = now
        self.timeZone = timeZone
        self.newID = newID
        self.locale = locale
        self.words = words
        isRecording = book.isRecording
        rows = book.load().map { DeveloperLogRow($0, id: newID()) }
    }

    /// The most lines kept.
    public var capacity: Int { book.capacity }

    /// Many lines at once — one change and one write, not one per line.
    public func append(_ messages: [String]) {
        guard isRecording, !messages.isEmpty else { return }
        let timestamp = now()
        let entries = messages.map { DeveloperLogEntry(timestamp: timestamp, message: $0) }
        rows.append(contentsOf: entries.map { DeveloperLogRow($0, id: newID()) })
        if rows.count > book.capacity {
            rows.removeFirst(rows.count - book.capacity)
        }
        book.append(entries)
    }

    /// Lines made only while developer mode is on, worded the way the screens word them.
    public func append(_ lines: () -> [DeveloperLogLine]) {
        guard isRecording else { return }
        append(lines().map(words))
    }

    /// The rows whose message holds `query`, case aside and as the user's language matches text — every row for an
    /// empty query. The log window's search.
    public func rows(matching query: String) -> [DeveloperLogRow] {
        guard !query.isEmpty else { return rows }
        return rows.filter { $0.message.range(of: query, options: .caseInsensitive, locale: locale) != nil }
    }

    /// Empties the log, kept copy included.
    public func clear() {
        rows.removeAll()
        book.clear()
    }

    /// The name the save panel suggests for a copy — `<fileStem>-log-<yyyyMMdd>-<HHmmss>.<extension>`, the moment it
    /// is saved in the user's time zone.
    public func suggestedCopyName(fileStem: String) -> String {
        "\(fileStem)-log-\(FileNameStamp.of(now(), in: timeZone)).\(copyFileExtension)"
    }

    /// The filename extension a saved copy takes.
    public var copyFileExtension: String {
        book.copyFileExtension
    }

    /// Saves `rows` — the ones the window shows — to a file the user chose, in the copy's own form. `nil` when it
    /// went through; else why it couldn't be written, for the window to say.
    public func export(_ rows: [DeveloperLogRow], to url: URL) -> SaveFailure? {
        do {
            try book.saveCopy(rows.map { DeveloperLogEntry(timestamp: $0.timestamp, message: $0.message) }, to: url)
            return nil
        } catch {
            return SaveFailure(error)
        }
    }
}

/// A moment in a file name — `yyyyMMdd-HHmmss`, in the Gregorian calendar and Western digits whatever the language,
/// so saved files don't overwrite each other and sort by date.
enum FileNameStamp {
    static func of(_ date: Date, in timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let moment = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        func digits(_ value: Int?, _ width: Int) -> String {
            let written = String(value ?? 0)
            return String(repeating: "0", count: max(0, width - written.count)) + written
        }
        let day = digits(moment.year, 4) + digits(moment.month, 2) + digits(moment.day, 2)
        let time = digits(moment.hour, 2) + digits(moment.minute, 2) + digits(moment.second, 2)
        return day + "-" + time
    }
}

extension KeptList {
    /// What a spot of Corner kept, from the Domain's spot.
    static func places(at spot: ScreenSpot) -> KeptList {
        .cornerPlaces(PaletteSpot(spot))
    }
}
