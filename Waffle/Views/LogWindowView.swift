//
//  LogWindowView.swift
//  Waffle — Views
//
//  The developer log's window: the lines, a search, and saving a copy.
//

import AppKit
import Presentation
import SwiftUI
import UniformTypeIdentifiers

/// The log window, made the first time it is asked for — an AppKit window, as the permission window is: the app has
/// no window SwiftUI would open at launch. Settings ▸ Developer opens it; turning developer mode off closes it.
final class LogWindow: LogWindowPresenter {
    /// Whether the log window stays above other apps' windows — the screen's own, like the pane kept open.
    static let alwaysOnTopKey = "developerMode.logWindow.alwaysOnTop"

    private let log: DeveloperLog
    private let interface: InterfaceSettingsViewModel
    private let appName: String
    private let fileStem: String
    private let host: (LogWindowView) -> NSViewController
    private var window: NSWindow?

    /// - Parameters:
    ///   - fileStem: the app's file name, which a saved copy's suggested name starts with.
    ///   - host: puts the window's view in a controller — the composition root's, which picks where the view keeps
    ///     its own state.
    init(log: DeveloperLog, interface: InterfaceSettingsViewModel, appName: String, fileStem: String,
         host: @escaping (LogWindowView) -> NSViewController) {
        self.log = log
        self.interface = interface
        self.appName = appName
        self.fileStem = fileStem
        self.host = host
    }

    func show() {
        if window == nil {
            let hosting = host(LogWindowView(log: log, fileStem: fileStem))
            let window = NSWindow(contentViewController: hosting)
            // "<app> Log", not "Log": the Dock's window list and the Window menu tell it from other apps' logs.
            window.title = String(localized: "\(appName) Log")
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            window.isReleasedWhenClosed = false
            window.appearance = interface.appearance.nsAppearance
            window.setContentSize(NSSize(width: 640, height: 480))
            window.center()
            self.window = window
        }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
        // Activation is only a request; until it lands the window would wait behind the active app's.
        window?.orderFrontRegardless()
    }

    func close() {
        window?.close()
        window = nil
    }
}

/// The developer log's window: the rows with their times in a selectable monospaced column, a search field on top, and
/// a bar below with **Always on top**, **Save Log…**, **Jump to latest** and **Clear Log**.
///
/// Follows the newest line while the user is at the bottom; scrolling up lets go, scrolling back down takes hold again.
/// Whether it is at the bottom is read from the `NSScrollView` underneath (`ScrollAtBottomObserver`) — SwiftUI's own
/// ways don't hear every scroll on macOS 14.
struct LogWindowView: View {
    @Bindable var log: DeveloperLog
    /// The app's file name, which a saved copy's suggested name starts with.
    let fileStem: String
    @AppStorage(LogWindow.alwaysOnTopKey) private var alwaysOnTop = false

    /// Starts true, so a window just opened doesn't flash **Jump to latest** before the observer is wired.
    @State private var isAtBottom = true
    @State private var searchText = ""
    /// Why the last save didn't go through, while the alert says so.
    @State private var saveFailure: SaveFailure?

    /// Within this many points of the bottom still counts as the bottom.
    private static let bottomTolerance: CGFloat = 24
    /// The marker under the last row — a scroll to it reaches the true bottom.
    private static let tailID = "logwindow.tail"
    /// Room kept for the vertical scroller, so the rows don't move when it appears.
    private static let scrollbarGutter: CGFloat = 16

    /// The rows the search keeps — every row while it is empty.
    private var visibleEntries: [DeveloperLogRow] {
        log.rows(matching: searchText)
    }

    var body: some View {
        // The width is read outside the scroll view: inside, it changes when the scroller appears.
        GeometryReader { outerGeo in
            let contentWidth = max(0, outerGeo.size.width - Self.scrollbarGutter)

            ScrollViewReader { proxy in
                VStack(spacing: 0) {
                    searchBar
                    Divider()
                    logScroll(contentWidth: contentWidth)
                    Divider()
                    LogQuickOptionsBar(
                        alwaysOnTop: $alwaysOnTop,
                        log: log,
                        canJumpToBottom: !isAtBottom,
                        canSaveLog: !visibleEntries.isEmpty,
                        onJumpToBottom: {
                            withAnimation(.easeOut(duration: 0.2)) {
                                proxy.scrollTo(Self.tailID, anchor: .bottom)
                            }
                        },
                        onSaveLog: { saveLog() }
                    )
                }
                .onChange(of: log.rows.count) { _, _ in
                    guard isAtBottom, !visibleEntries.isEmpty else { return }
                    withAnimation(.easeOut(duration: 0.15)) {
                        proxy.scrollTo(Self.tailID, anchor: .bottom)
                    }
                }
                .onAppear {
                    if !visibleEntries.isEmpty {
                        proxy.scrollTo(Self.tailID, anchor: .bottom)
                    }
                }
            }
        }
        .frame(minWidth: 500, minHeight: 360)
        .background(LogWindowLevel(keepsOnTop: alwaysOnTop))
        .alert(String(localized: "Save Log"), isPresented: isShowingSaveFailure, presenting: saveFailure) { _ in
        } message: { failure in
            Text(SaveFailureWords.message(failure))
        }
    }

    private var isShowingSaveFailure: Binding<Bool> {
        Binding(get: { saveFailure != nil }, set: { if !$0 { saveFailure = nil } })
    }

    private var searchBar: some View {
        SearchField(text: $searchText, placeholder: String(localized: "Search log"))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }

    /// The rows at a fixed width — `outer width − gutter` — so they stay put whether a scroller shows or not.
    private func logScroll(contentWidth: CGFloat) -> some View {
        ScrollView {
            // Leading: a centred stack would move the rows by half the gutter when scrolling becomes possible.
            VStack(alignment: .leading, spacing: 0) {
                LazyVStack(alignment: .leading, spacing: 4) {
                    if visibleEntries.isEmpty {
                        Text(searchText.isEmpty
                             ? String(localized: "No log entries yet.")
                             : String(localized: "No matching entries."))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else {
                        ForEach(visibleEntries) { entry in
                            LogEntryRow(entry: entry).id(entry.id)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .textSelection(.enabled)
                .frame(width: contentWidth, alignment: .leading)

                Color.clear
                    .frame(height: 1)
                    .id(Self.tailID)

                ScrollAtBottomObserver(isAtBottom: $isAtBottom, tolerance: Self.bottomTolerance)
                    .frame(width: 0, height: 0)
            }
        }
    }

    /// Saves the rows shown — the search's, when there is one: what is saved is what is seen.
    private func saveLog() {
        let snapshot = visibleEntries
        guard !snapshot.isEmpty else { return }

        let panel = NSSavePanel()
        panel.allowedContentTypes = UTType(filenameExtension: log.copyFileExtension).map { [$0] } ?? []
        panel.nameFieldStringValue = log.suggestedCopyName(fileStem: fileStem)
        panel.title = String(localized: "Save Log")
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        saveFailure = log.export(snapshot, to: url)
    }
}

/// Keeps the log window above other apps' windows while `keepsOnTop` is on.
private struct LogWindowLevel: NSViewRepresentable {
    let keepsOnTop: Bool

    func makeNSView(context: Context) -> NSView {
        let probe = NSView()
        DispatchQueue.main.async { apply(to: probe) }
        return probe
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { apply(to: nsView) }
    }

    private func apply(to view: NSView) {
        view.window?.level = keepsOnTop ? .floating : .normal
    }
}

/// Native `NSSearchField` wrapper — rounded bezel, magnifying-glass leading
/// icon, and the built-in clear (✕) button on the trailing side. We use the
/// AppKit control instead of a styled SwiftUI `TextField` so the affordances
/// match the rest of macOS exactly (font, focus ring, recent-searches
/// support if we ever want it).
///
/// The search follows the finished text. While an input method composes a
/// letter — Hangul, kana, pinyin — the field's string carries it unfinished
/// (`ㄷ`, `단ㅊ`), and a search for that matches nothing. The field's own live
/// action sends such strings, and skips sends when keys come fast, so the
/// last one sent could leave the list empty while the field shows a finished
/// word. Every change reaches the delegate, and the search gets the text
/// without its marked part.
private struct SearchField: NSViewRepresentable {
    @Binding var text: String
    let placeholder: String

    func makeNSView(context: Context) -> NSSearchField {
        let field = NSSearchField()
        field.placeholderString = placeholder
        field.delegate = context.coordinator
        // The clear button and Return come through the action.
        field.target = context.coordinator
        field.action = #selector(Coordinator.changed(_:))
        field.sendsSearchStringImmediately = true
        field.sendsWholeSearchString = false
        return field
    }

    func updateNSView(_ nsView: NSSearchField, context: Context) {
        // Measured without the marked part, like `text`: the letter being composed stays in the field.
        if Coordinator.finishedText(of: nsView) != text {
            nsView.stringValue = text
        }
        nsView.placeholderString = placeholder
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    @MainActor
    final class Coordinator: NSObject, NSSearchFieldDelegate {
        var text: Binding<String>
        init(text: Binding<String>) { self.text = text }

        /// Typing, deleting, pasting — every change to the text.
        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSSearchField else { return }
            publish(field)
        }

        @objc func changed(_ sender: NSSearchField) {
            publish(sender)
        }

        private func publish(_ field: NSSearchField) {
            let finished = Self.finishedText(of: field)
            if text.wrappedValue != finished {
                text.wrappedValue = finished
            }
        }

        /// The field's text without the letter an input method is still composing.
        static func finishedText(of field: NSSearchField) -> String {
            guard let editor = field.currentEditor() as? NSTextView, editor.hasMarkedText() else {
                return field.stringValue
            }
            return (editor.string as NSString).replacingCharacters(in: editor.markedRange(), with: "")
        }
    }
}

/// Bridges to the AppKit `NSScrollView` that SwiftUI builds the surrounding
/// `ScrollView` on, and pushes `isAtBottom` updates whenever scroll position
/// or content size changes. Placed as a 0×0 view inside the SwiftUI
/// `ScrollView`'s content so its `enclosingScrollView` resolves to the right
/// host.
///
/// We had a pure-SwiftUI GeometryReader version of this before and it didn't
/// work — macOS 14 doesn't re-evaluate that reader on every scroll tick, so
/// the magnet would never detect the user scrolling up and the Jump button
/// stayed hidden. The AppKit observer fires synchronously on every bounds
/// change.
private struct ScrollAtBottomObserver: NSViewRepresentable {
    @Binding var isAtBottom: Bool
    let tolerance: CGFloat

    func makeNSView(context: Context) -> NSView {
        let view = Observer()
        view.tolerance = tolerance
        view.onChange = { newValue in
            Task { @MainActor in
                if isAtBottom != newValue { isAtBottom = newValue }
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        guard let observer = nsView as? Observer else { return }
        observer.tolerance = tolerance
        observer.onChange = { newValue in
            Task { @MainActor in
                if isAtBottom != newValue { isAtBottom = newValue }
            }
        }
        // Content can grow without the bounds changing (new entry appended
        // while user was already at the bottom — documentView frame grows,
        // contentView bounds origin stays). Re-check on every SwiftUI update.
        observer.recheck()
    }

    private final class Observer: NSView {
        var onChange: ((Bool) -> Void)?
        var tolerance: CGFloat = 24

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            attach()
        }

        /// Resolve the host `NSScrollView`, force always-visible legacy
        /// scrollers (so the gutter is reserved and the content doesn't
        /// reflow when overflow toggles), and hook bounds/frame
        /// notifications. SwiftUI sometimes mounts the representable before
        /// the surrounding NSScrollView is in place, so we retry on the next
        /// runloop tick if `enclosingScrollView` isn't ready yet.
        private func attach() {
            NotificationCenter.default.removeObserver(self)
            guard let sv = enclosingScrollView else {
                DispatchQueue.main.async { [weak self] in self?.attach() }
                return
            }
            // CSS `scrollbar-gutter: stable` equivalent. Default macOS
            // overlay scrollers fade in/out and sit on top of content, which
            // means the layout reflows the instant overflow first occurs.
            // Legacy scrollers take a fixed gutter on the right and stay
            // visible, removing the shift.
            sv.scrollerStyle = .legacy
            sv.hasVerticalScroller = true
            sv.autohidesScrollers = false

            sv.contentView.postsBoundsChangedNotifications = true
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(scrollChanged(_:)),
                name: NSView.boundsDidChangeNotification,
                object: sv.contentView
            )
            if let doc = sv.documentView {
                doc.postsFrameChangedNotifications = true
                NotificationCenter.default.addObserver(
                    self,
                    selector: #selector(scrollChanged(_:)),
                    name: NSView.frameDidChangeNotification,
                    object: doc
                )
            }
            recheck()
        }

        @objc private func scrollChanged(_ notification: Notification) {
            recheck()
        }

        func recheck() {
            guard let sv = enclosingScrollView,
                  let doc = sv.documentView else {
                onChange?(true)
                return
            }
            let contentHeight = doc.frame.height
            let viewportHeight = sv.contentView.bounds.height
            let scrollOffset = sv.contentView.bounds.origin.y

            let atBottom: Bool
            if contentHeight <= viewportHeight {
                atBottom = true
            } else {
                let viewportBottomInContent = scrollOffset + viewportHeight
                atBottom = viewportBottomInContent >= contentHeight - tolerance
            }
            onChange?(atBottom)
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }
    }
}

private struct LogEntryRow: View {
    let entry: DeveloperLogRow

    /// The time zone dates on screen are in — the system's, as SwiftUI hands
    /// it to every view.
    @Environment(\.timeZone) private var timeZone

    /// Fixed-format timestamp, `HH:mm:ss` — locale-independent on purpose so
    /// log lines stay grep-friendly across users sharing screenshots/snippets.
    /// A format value, not a formatter object kept for the process.
    private var timeFormat: Date.VerbatimFormatStyle {
        Date.VerbatimFormatStyle(
            format: "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits):\(second: .twoDigits)",
            locale: Locale(identifier: "en_US_POSIX"), timeZone: timeZone, calendar: Calendar(identifier: .gregorian))
    }

    /// The moment to the nearest millisecond. A format style cuts the
    /// fraction off where `DateFormatter` rounded it, so a time half a
    /// millisecond short of a second read one second apart between the two.
    private var shownTime: Date {
        Date(timeIntervalSinceReferenceDate: (entry.timestamp.timeIntervalSinceReferenceDate * 1000).rounded() / 1000)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(timeFormat.format(shownTime))
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Text(entry.message)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.system(.callout, design: .monospaced))
    }
}

/// Quick-option bar for the log window. Modeled on ``QuickOptionsBar`` but
/// owns its own controls. Two zones with different visibility rules:
///   - the collapsible **Quick Options** section holds only the per-window
///     "always on top" flag (a *preference*, fine to tuck away);
///   - the row of action buttons (save, jump-to-latest, clear) sits *below*
///     the collapsible section and is **always shown**, regardless of the
///     expand/collapse state — these are frequent log-maintenance actions the
///     user shouldn't have to expand a panel to reach.
private struct LogQuickOptionsBar: View {
    @Binding var alwaysOnTop: Bool
    @Bindable var log: DeveloperLog
    /// `true` when the user has scrolled away from the bottom — the only
    /// time pressing **Jump to latest** would actually move them.
    let canJumpToBottom: Bool
    /// `false` when there's nothing visible to save (empty log, or search
    /// active with no matches).
    let canSaveLog: Bool
    /// Triggered by **Jump to latest**. Owned at the parent so it can reach
    /// the surrounding `ScrollViewReader` proxy.
    let onJumpToBottom: () -> Void
    /// Triggered by **Save Log…**. Owned at the parent because the save
    /// flow needs the current `searchText` to decide what to write.
    let onSaveLog: () -> Void

    @State private var isExpanded = true

    var body: some View {
        VStack(spacing: 0) {
            header

            // Collapsible zone — preference only.
            if isExpanded {
                Divider()
                optionToggle
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
            }

            // Always-visible zone — log-maintenance actions stay reachable
            // whether or not Quick Options is expanded.
            Divider()
            actionButtons
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
        }
        .animation(.easeInOut(duration: 0.2), value: isExpanded)
    }

    private var header: some View {
        HStack(spacing: 6) {
            Button {
                isExpanded.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    Text("Quick Options")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    /// The one collapsible control — the per-window "always on top" flag.
    private var optionToggle: some View {
        Toggle(isOn: $alwaysOnTop) {
            Text("Always on top")
        }
            .help(Text("Keeps the log window above other apps' windows so nothing covers it."))
            .toggleStyle(.checkbox)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Always-visible log-maintenance actions: save to file (left), jump to
    /// latest + clear (right).
    private var actionButtons: some View {
        HStack {
            Button(action: onSaveLog) {
                Text("Save Log…")
            }
                .disabled(!canSaveLog)
            Spacer()
            Button(action: onJumpToBottom) {
                Text("Jump to latest")
            }
                .disabled(!canJumpToBottom)
            Button {
                log.clear()
            } label: {
                Text("Clear Log")
            }
                .disabled(log.rows.isEmpty)
        }
    }
}
