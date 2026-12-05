import AppKit
import CoreGraphics
import Domain
import Foundation

/// 창 하나뿐인 세상 — 앞의 창이고, 그 창이 덮는 모든 점 아래의 창이다.
@MainActor
public final class FakeWindows: WindowGateway {
    public var frame: CGRect?
    /// How the "app" bends a requested frame. Identity by default.
    public var constrain: (CGRect) -> CGRect = { $0 }
    /// The name its app gives.
    public var appName: String? = "Notes"
    private let handle = WindowHandle(processID: 42, token: 7)

    public init(frame: CGRect?) { self.frame = frame }

    public func frontmostWindow() -> TargetWindow? {
        frame.map { TargetWindow(handle: handle, frame: $0) }
    }

    /// The one window is under every point it covers.
    public func window(at point: CGPoint) -> TargetWindow? {
        guard let frame, frame.contains(point) else { return nil }
        return TargetWindow(handle: handle, frame: frame)
    }

    public func frame(of window: WindowHandle) -> CGRect? {
        window == handle ? frame : nil
    }

    public func setFrame(_ frame: CGRect, of window: WindowHandle) -> CGRect? {
        guard window == handle, self.frame != nil else { return nil }
        self.frame = constrain(frame)
        return self.frame
    }

    public func appName(of window: WindowHandle) -> String? {
        window == handle ? appName : nil
    }

    /// An icon of the size asked for — no pixels; the size is what a test looks at.
    public func appIcon(of window: WindowHandle, side: Int) -> AppIcon? {
        window == handle ? AppIcon(width: side, height: side, pixels: []) : nil
    }

    public func watchFrontWindow(_ changed: @escaping @MainActor () -> Void) {}
    public func stopWatchingFrontWindow() {}
}

@MainActor
public final class FakeScreens: ScreenGateway {
    private let all: [DisplayScreen]
    public var pointer = CGPoint(x: 10, y: 10)

    public init(_ screens: DisplayScreen...) { all = screens }

    public func screens() -> [DisplayScreen] { all }
    public func pointerLocation() -> CGPoint { pointer }
}

/// macOS 배치의 대역 — 어디서 배치하는지, 지금 미리 보기가 어디 떠 있는지.
@MainActor
public final class FakeTiling: SystemTilingGateway {
    public var untiled: Set<ScreenSpot> = []
    public var previewFrame: CGRect?
    /// ⌥ held.
    public var anywhere = false
    public private(set) var watched = 0

    public init() {}

    public func tiles(at spot: ScreenSpot) -> Bool { !untiled.contains(spot) }
    public func tilesAnywhere() -> Bool { anywhere }
    public func beginWatching() { watched += 1 }
    public func preview() -> CGRect? { previewFrame }
}

/// 마우스 왼쪽 단추의 대역 — 보고 있는지, 그리고 누르기 · 끌기 · 놓기를 흘려 보낸다.
@MainActor
public final class FakeMouse: MouseWatcher {
    private var event: (@MainActor (MouseButtonEvent) -> Void)?

    public init() {}

    public var isWatched: Bool { event != nil }

    public func watch(_ event: @escaping @MainActor (MouseButtonEvent) -> Void) { self.event = event }
    public func stopWatching() { event = nil }

    public func send(_ received: MouseButtonEvent) { event?(received) }
}

/// 통째로 다시 쓰는 목록의 대역이 받은 일 — 받은 차례대로.
public enum ListStep: Equatable, Sendable {
    case keepAside, save, remove
}

/// 배치 목록을 메모리에. `unreadable` 이면 `saved` 말고도 읽지 못하는 것을 남긴 목록이다 — 저장이 그 위에 쓸 때까지.
@MainActor
public final class FakeLayouts: LayoutShortcutRepository {
    public var saved: [LayoutShortcut]
    public var unreadable: Bool
    public private(set) var steps: [ListStep] = []

    public init(_ layouts: [LayoutShortcut] = [], unreadable: Bool = false) {
        saved = layouts
        self.unreadable = unreadable
    }

    public func load() -> KeptList<LayoutShortcut> { KeptList(elements: saved, hasUnreadable: unreadable) }

    public func save(_ layouts: [LayoutShortcut]) {
        saved = layouts
        unreadable = false
        steps.append(.save)
    }

    public func keepAside() { steps.append(.keepAside) }
}

/// 단축키 서비스의 대역 — 칸마다 키 묶음 하나. 누른 키 하나는 진짜처럼 읽어(키 코드와, ⌘ ⌥ ⌃ ⇧ 만의 Carbon 수) 그 묶음과 같을 때
/// 맞는다.
@MainActor
public final class FakeHotkeys: HotkeyGateway {
    public var stored: [ShortcutSlot: Hotkey] = [:]
    public private(set) var watched: [ShortcutSlot: @MainActor () -> Void] = [:]
    /// Combinations macOS or another app holds.
    public var takenElsewhere: Set<Hotkey> = []

    public init() {}

    /// The combination a key press stands for, as the hotkey service reads one: its key code, and its
    /// modifiers in Carbon's numbers — ⌘ ⌥ ⌃ ⇧ only; Fn and the keypad's mark don't count.
    public static func keys(of press: KeyPress) -> Hotkey {
        let flags = NSEvent.ModifierFlags(rawValue: press.modifierFlags)
        let carbon: [(NSEvent.ModifierFlags, Int)] = [(.command, 0x100), (.shift, 0x200), (.option, 0x800), (.control, 0x1000)]
        return Hotkey(keyCode: press.keyCode, modifiers: carbon.reduce(0) { flags.contains($1.0) ? $0 | $1.1 : $0 })
    }

    public func keys(in slot: ShortcutSlot) -> Hotkey? { stored[slot] }
    public func setKeys(_ keys: Hotkey?, in slot: ShortcutSlot) { stored[slot] = keys }
    public func keys(in slot: ShortcutSlot, match press: KeyPress) -> Bool { stored[slot] == Self.keys(of: press) }
    public func copyKeys(from source: ShortcutSlot, to destination: ShortcutSlot) { stored[destination] = stored[source] }
    public func clearKeys(in slot: ShortcutSlot) { stored[slot] = nil }
    public func watch(_ slot: ShortcutSlot, _ pressed: @escaping @MainActor () -> Void) { watched[slot] = pressed }
    public func stopWatching(_ slot: ShortcutSlot) { watched[slot] = nil }
    /// Free unless macOS or another app holds them, or a watched slot here does — as the real ones are.
    public func isAvailable(_ keys: Hotkey) -> Bool {
        !takenElsewhere.contains(keys) && !watched.keys.contains { stored[$0] == keys }
    }

    /// The keys of `slot` pressed, anywhere.
    public func press(_ slot: ShortcutSlot) { watched[slot]?() }

    /// `keys` pressed, anywhere — every slot watched with those keys hears it, as the hotkey service
    /// tells every name that has them.
    public func press(keys: Hotkey) {
        for (slot, pressed) in watched where stored[slot] == keys { pressed() }
    }
}

/// 앱의 설정을 메모리에 — 쓴 값만 들어 있고, 쓰면 지켜보는 쪽에 곧바로 알린다(UserDefaults 처럼).
@MainActor
public final class FakeSettings: SettingsRepository {
    public var bools: [Setting: Bool] = [:]
    public var ints: [Setting: Int] = [:]
    public var doubles: [Setting: Double] = [:]
    public var appearanceValue: Appearance?
    public var languageValue: LanguageChoice?
    /// How many times a value was written.
    public private(set) var writes = 0
    private var watchers: [Int: @MainActor () -> Void] = [:]
    private var lastWatch = 0

    public init() {}

    public func bool(_ setting: Setting) -> Bool? { bools[setting] }
    public func int(_ setting: Setting) -> Int? { ints[setting] }
    public func double(_ setting: Setting) -> Double? { doubles[setting] }
    public func set(_ value: Bool, for setting: Setting) { bools[setting] = value; wrote() }
    public func set(_ value: Int, for setting: Setting) { ints[setting] = value; wrote() }
    public func set(_ value: Double, for setting: Setting) { doubles[setting] = value; wrote() }

    public func appearance() -> Appearance? { appearanceValue }
    public func setAppearance(_ appearance: Appearance) { appearanceValue = appearance; wrote() }
    public func languageChoice() -> LanguageChoice? { languageValue }
    public func setLanguageChoice(_ choice: LanguageChoice) { languageValue = choice; wrote() }

    /// How many watches are on.
    public var watcherCount: Int { watchers.count }

    public func watchChanges(_ changed: @escaping @MainActor () -> Void) -> SettingsWatch {
        lastWatch += 1
        watchers[lastWatch] = changed
        let id = lastWatch
        return SettingsWatch { [weak self] in self?.end(id) }
    }

    /// A value changed somewhere else in the app — the watchers hear it.
    public func changedElsewhere() {
        for changed in Array(watchers.values) { changed() }
    }

    private func wrote() {
        writes += 1
        changedElsewhere()
    }

    fileprivate func end(_ id: Int) { watchers[id] = nil }
}

/// 모서리 자리들을 메모리에. `unreadable` 인 자리는 `kept` 말고도 읽지 못하는 것을 남긴 자리다 — 저장 · 지우기가 그 위에
/// 쓸 때까지.
@MainActor
public final class FakeCornerPlaces: CornerPaletteRepository {
    public var kept: [ScreenSpot: [CornerPaletteItem]] = [:]
    public var unreadable: Set<ScreenSpot> = []
    public private(set) var steps: [ScreenSpot: [ListStep]] = [:]

    public init() {}

    public func items(at spot: ScreenSpot) -> KeptList<CornerPaletteItem>? {
        if unreadable.contains(spot) { return KeptList(elements: kept[spot] ?? [], hasUnreadable: true) }
        return kept[spot].map { KeptList(elements: $0, hasUnreadable: false) }
    }

    public func save(_ items: [CornerPaletteItem], at spot: ScreenSpot) {
        unreadable.remove(spot)
        kept[spot] = items
        steps[spot, default: []].append(.save)
    }

    public func remove(at spot: ScreenSpot) {
        unreadable.remove(spot)
        kept[spot] = nil
        steps[spot, default: []].append(.remove)
    }

    public func keepAside(at spot: ScreenSpot) { steps[spot, default: []].append(.keepAside) }
}

/// 설정 파일의 대역 — 내보내면 `exported` 를 주고, 가져올 때는 `refusal` 이 있으면 그것으로 거절한다.
/// 무엇을 내보내라 · 가져오라 · 지우라고 했는지 적어 둔다.
@MainActor
public final class FakeArchive: SettingsArchive {
    public let fileExtension = "plist"
    public var exported = Data("settings".utf8)
    public var refusal: SettingsImportError?
    public private(set) var imported: [Data] = []
    public private(set) var exportedParts: [[SettingsPart]] = []
    public private(set) var takenParts: [[SettingsPart]] = []
    public private(set) var clearedParts: [[SettingsPart]] = []
    public private(set) var removals = 0
    /// What an import or a removal also does to the rest of the kept settings — the layouts, say.
    public var onReplace: (@MainActor () -> Void)?

    public init() {}

    public func exportData(_ parts: [SettingsPart]) -> Data? {
        exportedParts.append(parts)
        return exported
    }

    public func importData(_ data: Data, taking: [SettingsPart], clearing: [SettingsPart]) throws(SettingsImportError) {
        if let refusal { throw refusal }
        imported.append(data)
        takenParts.append(taking)
        clearedParts.append(clearing)
        onReplace?()
    }

    public func removeAll() {
        removals += 1
        onReplace?()
    }
}

/// 사용자가 고른 파일들을 메모리에.
public final class FakeFiles: UserFiles, @unchecked Sendable {
    // @unchecked: the tests use it from one task at a time.
    public var contents: [URL: Data] = [:]
    /// Writing fails with this, when set.
    public var writeError: FileWriteFailure?

    public init() {}

    public func write(_ data: Data, to url: URL) throws(FileWriteFailure) {
        if let writeError { throw writeError }
        contents[url] = data
    }

    public func read(from url: URL) -> Data? {
        contents[url]
    }
}

/// macOS 의 대역 — 로그인 항목, Dock 아이콘, 다음 실행의 언어와 방향, 다시 실행한 횟수.
@MainActor
public final class FakeSystem: AppSystem {
    public var launchesAtLogin = false
    /// The system refuses the login item.
    public var refuses = false
    public private(set) var dockIcon: Bool?
    /// The languages of the next launch — `.some(nil)`: the system's own order.
    public private(set) var preferredLanguages: [String]??
    public private(set) var rightToLeft: Bool?
    public private(set) var relaunches = 0
    /// The system can't start the new copy.
    public var relaunchFailure: RelaunchFailure?
    public var thisLaunch = LaunchFacts(isRelaunch: false, openEvent: .openApplication(markedAsLoginItem: false))

    public init() {}

    public func setLaunchesAtLogin(_ on: Bool) -> Bool {
        if refuses { return false }
        launchesAtLogin = on
        return true
    }

    public func showDockIcon(_ shows: Bool) { dockIcon = shows }
    public func setPreferredLanguages(_ codes: [String]?) { preferredLanguages = .some(codes) }
    public func setRightToLeftLayout(_ on: Bool) { rightToLeft = on }
    public func relaunch() async -> RelaunchFailure? {
        relaunches += 1
        return relaunchFailure
    }
}

/// 손쉬운 사용 권한의 대역.
@MainActor
public final class FakePermission: AccessibilityPermissionGateway {
    public var trusted = false
    public private(set) var openedSettings = 0
    private var mayHaveChanged: (@MainActor () -> Void)?

    public init() {}

    public func isTrusted() -> Bool { trusted }
    public func openSystemSettings() { openedSettings += 1 }
    public func watchForChanges(_ mayHaveChanged: @escaping @MainActor () -> Void) { self.mayHaveChanged = mayHaveChanged }

    /// The app came forward.
    public func appCameForward() { mayHaveChanged?() }
}

/// 개발자 로그를 메모리에 — 담은 줄과, 마지막에 받은 "최근 몇 줄".
@MainActor
public final class FakeDeveloperLogStore: DeveloperLogStore {
    public private(set) var stored: [DeveloperLogEntry]
    public private(set) var lastLimit: Int?
    /// What `saveCopy` was handed last, and where; set `copyFailure` to make it fail.
    public private(set) var copies: [(entries: [DeveloperLogEntry], url: URL)] = []
    public var copyFailure: FileWriteFailure?

    public init(_ stored: [DeveloperLogEntry] = []) {
        self.stored = stored
    }

    public func load() -> [DeveloperLogEntry] { stored }

    public func append(_ entries: [DeveloperLogEntry], keepingLast limit: Int) {
        stored = Array((stored + entries).suffix(limit))
        lastLimit = limit
    }

    public func clear() { stored = [] }

    public var copyFileExtension: String { "txt" }

    public func saveCopy(_ entries: [DeveloperLogEntry], to url: URL) throws(FileWriteFailure) {
        if let copyFailure { throw copyFailure }
        copies.append((entries, url))
    }
}
