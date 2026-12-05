import CoreGraphics
import Domain
import Foundation
import PortFakes
@testable import Presentation
import Testing

/// 개발자 로그 — 한 번에 한 묶음, 받은 시계의 시각과 id, 화면이 짓는 글, 사용자의 언어로 찾기, 남긴 사본까지 비우는 지우기. 그리고
/// 개발자 모드를 켠 동안만, 최근 줄만, 끄면 지운다.
@MainActor
struct DeveloperLogTests {
    /// 어떻게 떴는지 — 다시 실행은 인자로 안다. 손으로 열면 열기 이벤트가 있고, 로그인 항목(SMAppService)은 이벤트 없이 뜬다 — 이벤트가
    /// 없으면 로그인 시 실행이 켜져 있을 때만 로그인 때로 본다. 예전 로그인 항목은 열기 이벤트에 표시를 달았다.
    @Test
    func howALaunchStartedIsReadFromWhatTheAppSees() {
        #expect(LaunchKind.of(isRelaunch: true, openEvent: .absent, launchesAtLogin: true) == .relaunched)
        #expect(LaunchKind.of(isRelaunch: false, openEvent: .absent, launchesAtLogin: true) == .atLogin)
        #expect(LaunchKind.of(isRelaunch: false, openEvent: .absent, launchesAtLogin: false) == .normal)
        #expect(LaunchKind.of(isRelaunch: false, openEvent: .openApplication(markedAsLoginItem: false), launchesAtLogin: true) == .normal)
        #expect(LaunchKind.of(isRelaunch: false, openEvent: .openApplication(markedAsLoginItem: true), launchesAtLogin: false) == .atLogin)
        #expect(LaunchKind.of(isRelaunch: false, openEvent: .other, launchesAtLogin: true) == .normal)
    }

    private func makeLog(_ store: FakeDeveloperLogStore = FakeDeveloperLogStore(), developerMode: Bool = true,
                         settings: FakeSettings = FakeSettings(), capacity: Int = 10_000, now: Date = .distantPast,
                         timeZone: TimeZone = TimeZone(identifier: "UTC")!,
                         locale: Locale = Locale(identifier: "en_US")) -> DeveloperLog {
        if developerMode { settings.set(true, for: .developerMode) }
        var next = 0
        return DeveloperLog(book: DeveloperLogBook(store: store, settings: settings, capacity: capacity),
                            now: { now }, timeZone: timeZone,
                            newID: {
                                next += 1
                                return UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", next))!
                            },
                            locale: locale, words: { line in "worded \(line)" })
    }

    /// 개발자 모드가 꺼져 있으면 아무것도 남지 않는다 — 켠 동안 남은 로그는 시작할 때 지우고, 줄은 버린다.
    @Test
    func nothingIsKeptWithDeveloperModeOff() {
        let store = FakeDeveloperLogStore([DeveloperLogEntry(timestamp: .distantPast, message: "left")])
        let log = makeLog(store, developerMode: false)
        #expect(!log.isRecording)
        #expect(log.rows.isEmpty)
        #expect(store.stored.isEmpty)

        log.append(["dropped"])
        log.append { [.settingsReset] }
        #expect(log.rows.isEmpty)
        #expect(store.stored.isEmpty)
    }

    /// 끄면 그 선택을 두고, 창의 줄도 남긴 줄도 지운다.
    @Test
    func turningDeveloperModeOffDeletesTheLog() {
        let store = FakeDeveloperLogStore()
        let settings = FakeSettings()
        let log = makeLog(store, settings: settings)
        log.append(["a"])

        log.isRecording = false
        #expect(settings.bool(.developerMode) == false)
        #expect(log.rows.isEmpty)
        #expect(store.stored.isEmpty)

        log.isRecording = true
        log.append(["b"])
        #expect(settings.bool(.developerMode) == true)
        #expect(log.rows.map(\.message) == ["b"])
    }

    /// 끄면 로그 창도 닫는다 — 창은 개발자 칸에서만 열리므로, 꺼진 채 남으면 돌아갈 길이 없다. 켤 때는 건드리지 않는다.
    @Test
    func turningDeveloperModeOffClosesTheLogWindow() {
        final class Window: LogWindowPresenter {
            var closes = 0
            func close() { closes += 1 }
        }
        let window = Window()
        let log = makeLog()
        log.window = window
        log.isRecording = true
        #expect(window.closes == 0)
        log.isRecording = false
        #expect(window.closes == 1)
        log.isRecording = true
        #expect(window.closes == 1)
    }

    /// 최근 줄만 — 창에도 남긴 것에도.
    @Test
    func onlyTheLatestLinesAreKept() {
        let store = FakeDeveloperLogStore()
        let log = makeLog(store, capacity: 3)
        log.append(["1", "2"])
        log.append(["3", "4", "5"])
        #expect(log.rows.map(\.message) == ["3", "4", "5"])
        #expect(store.stored.map(\.message) == ["3", "4", "5"])
        #expect(store.lastLimit == 3)
    }

    /// 줄은 개발자 모드를 켠 동안에만 만든다.
    @Test
    func linesAreMadeOnlyWhileDeveloperModeIsOn() {
        let log = makeLog(developerMode: false)
        var made = 0
        log.append { made += 1; return [.settingsReset] }
        #expect(made == 0)
        log.isRecording = true
        log.append { made += 1; return [.settingsReset] }
        #expect(made == 1)
        #expect(log.rows.map(\.message) == ["worded settingsReset"])
    }

    @Test
    func appendsInBatchesAndClears() {
        let store = FakeDeveloperLogStore([DeveloperLogEntry(timestamp: .distantPast, message: "old")])
        let time = Date(timeIntervalSince1970: 42)
        let log = makeLog(store, now: time)
        #expect(log.rows.map(\.message) == ["old"])

        log.append(["a", "b"])
        #expect(log.rows.map(\.message) == ["old", "a", "b"])
        #expect(store.stored.map(\.timestamp) == [.distantPast, time, time])
        #expect(log.rows.map(\.id.uuidString) == ["00000000-0000-0000-0000-000000000001",
                                                  "00000000-0000-0000-0000-000000000002",
                                                  "00000000-0000-0000-0000-000000000003"])

        log.clear()
        #expect(log.rows.isEmpty)
        #expect(store.stored.isEmpty)
    }

    @Test
    func theSearchMatchesCaseAsideInTheUsersLanguage() {
        let log = makeLog()
        log.append(["Placed: Ä", "Corner: b", "other"])
        #expect(log.rows(matching: "").map(\.message) == ["Placed: Ä", "Corner: b", "other"])
        #expect(log.rows(matching: "PLACED").map(\.message) == ["Placed: Ä"])
        #expect(log.rows(matching: "ä").map(\.message) == ["Placed: Ä"])
        #expect(log.rows(matching: "nothing").isEmpty)
    }

    /// 저장한 사본은 창이 보이는 줄 그대로다 — 사본의 꼴은 저장소의 것. 이름은 앱 · log · 그때.
    @Test
    func aSavedCopyIsTheRowsShown() throws {
        let store = FakeDeveloperLogStore()
        let seoul = try #require(TimeZone(identifier: "Asia/Seoul"))
        let log = makeLog(store, now: Date(timeIntervalSince1970: 1_764_032_400), timeZone: seoul)
        log.append(["격자 line", "other"])
        let file = URL(filePath: "/exports/log.txt")

        #expect(log.export(log.rows(matching: "격자"), to: file) == nil)
        #expect(store.copies.map(\.url) == [file])
        #expect(store.copies.first?.entries == [DeveloperLogEntry(timestamp: Date(timeIntervalSince1970: 1_764_032_400),
                                                                   message: "격자 line")])
        #expect(log.suggestedCopyName(fileStem: "Waffle") == "Waffle-log-20251125-100000.txt")

        store.copyFailure = .noPermission
        #expect(log.export(log.rows, to: file) == .noPermission)
        store.copyFailure = .outOfSpace
        #expect(log.export(log.rows, to: file) == .outOfSpace)
    }

    /// 놓기의 숫자는 어느 언어든 같은 글자로 — 사각형은 `x,y 너비×높이`, 격자는 `열×행`, 칸은 0 부터 센 `열,행 열 수×행 수`, 소수는
    /// 한 자리까지. 창이 없으면 숫자가 없다.
    @Test
    func aPlacementsNumbersAreWrittenTheSameInEveryLanguage() {
        let report = PlacementReport(outcome: .placed(CGRect(x: 960, y: 25, width: 900.5, height: 1055)),
                                     grid: GridSize(columns: 2, rows: 1),
                                     area: GridArea(column: 1, row: 0, columnSpan: 1, rowSpan: 1), appName: "Notes",
                                     workArea: CGRect(x: 0, y: 25, width: 1920, height: 1055),
                                     from: CGRect(x: -100, y: 100, width: 500, height: 500),
                                     to: CGRect(x: 960, y: 25, width: 960, height: 1055))
        guard case .placed(.gridPanel, let facts) = DeveloperLogLine.placement(.gridPanel, report) else {
            Issue.record("not a placement")
            return
        }
        #expect(facts == PlacementFacts(app: "Notes", grid: "2×1", area: "1,0 1×1", screen: "0,25 1920×1055",
                                        from: "-100,100 500×500", to: "960,25 960×1055", took: "960,25 900.5×1055"))

        let failed = PlacementReport(outcome: .failed, grid: report.grid, area: report.area, appName: nil,
                                     from: report.from)
        #expect(DeveloperLogLine.placement(.corner, failed)
                == .notPlaced(.corner, PlacementFacts(app: nil, grid: "2×1", area: "1,0 1×1", screen: nil,
                                                      from: "-100,100 500×500", to: nil, took: nil)))
        #expect(DeveloperLogLine.placement(.layoutShortcut, PlacementReport(outcome: .noWindow, grid: report.grid,
                                                                            area: report.area))
                == .noWindow(.layoutShortcut))
    }

    /// 권한이 생기고 없어지는 것, 권한 창을 띄운 것을 적는다.
    @Test
    func thePermissionsComingAndGoingIsWritten() {
        let permission = FakePermission()
        let monitor = AccessibilityMonitor(access: AccessibilityAccess(permission: permission), ticks: { _, _ in {} })
        var written: [DeveloperLogLine] = []
        monitor.developerLog = { written += $0() }

        monitor.presentPermissionWindow()
        permission.trusted = true
        monitor.refresh()
        monitor.refresh()
        permission.trusted = false
        monitor.refresh()

        #expect(written == [.permissionWindowShown, .permissionChanged(granted: true), .permissionChanged(granted: false)])
    }

    /// 내보내기 · 가져오기 · 초기화와 다시 실행을 적는다 — 초기화는 하기 전에(개발자 모드도 꺼진다).
    @Test
    func settingsFilesAndResetsAreWritten() async {
        let system = FakeSystem()
        let settings = AppSettingsViewModel(launchAtLogin: LaunchAtLogin(system: system),
                                            transfer: SettingsTransfer(archive: FakeArchive(), files: FakeFiles(),
                                                                       system: system, layouts: Self.layouts()),
                                            fileName: "Waffle", now: { .distantPast }, timeZone: .gmt, sleep: { _ in })
        var written: [DeveloperLogLine] = []
        settings.developerLog = { written += $0() }

        _ = settings.exportSettings(to: URL(filePath: "/settings.plist"))
        _ = await settings.importSettings(from: URL(filePath: "/nothing.plist"))
        _ = await settings.resetAllSettings()

        #expect(written == [.settingsExported(.done), .settingsImported(.couldNotRead), .settingsReset])
    }

    /// 다시 실행이 실패하면 그 까닭을 적는다 — 가져온 설정은 들어갔다.
    @Test
    func aRelaunchThatFailsIsWritten() async {
        let system = FakeSystem()
        system.relaunchFailure = RelaunchFailure(domain: "NSOSStatusErrorDomain", code: -10810)
        let files = FakeFiles()
        let file = URL(filePath: "/settings.plist")
        files.contents[file] = Data("settings".utf8)
        let settings = AppSettingsViewModel(launchAtLogin: LaunchAtLogin(system: system),
                                            transfer: SettingsTransfer(archive: FakeArchive(), files: files,
                                                                       system: system, layouts: Self.layouts()),
                                            fileName: "Waffle", now: { .distantPast }, timeZone: .gmt, sleep: { _ in })
        let interface = InterfaceSettingsViewModel(settings: InterfaceSettings(store: FakeSettings(), system: system))
        var written: [DeveloperLogLine] = []
        settings.developerLog = { written += $0() }
        interface.developerLog = { written += $0() }

        #expect(await settings.importSettings(from: file) == .notRelaunched)
        #expect(await !interface.relaunch())

        let failed = DeveloperLogLine.relaunchFailed(domain: "NSOSStatusErrorDomain", code: -10810)
        #expect(written == [.settingsImported(.done), .relaunching(.importedSettings), failed,
                            .relaunching(.language), failed])
    }

    private static func layouts() -> LayoutShortcuts {
        LayoutShortcuts(repository: FakeLayouts(), hotkeys: FakeHotkeys(), settings: GridSettings(store: FakeSettings()),
                        newID: UUID.init)
    }
}
