import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 설정 ▸ 일반이 앱 밖으로 닿는 것 — 로그인 항목, 설정 파일, 그리고 내보낼 파일의 이름.
@MainActor
struct AppSettingsViewModelTests {
    private let system = FakeSystem()
    private let archive = FakeArchive()
    private let files = FakeFiles()
    private let file = URL(filePath: "/settings.plist")

    private func makeSettings(now: Date = Date(timeIntervalSince1970: 0),
                              timeZone: TimeZone = TimeZone(identifier: "UTC")!,
                              sleep: @escaping @Sendable (Duration) async throws -> Void = { _ in }) -> AppSettingsViewModel {
        AppSettingsViewModel(launchAtLogin: LaunchAtLogin(system: system),
                             transfer: SettingsTransfer(archive: archive, files: files, system: system,
                                                        layouts: LayoutShortcuts(repository: FakeLayouts(), hotkeys: FakeHotkeys(),
                                                                                 settings: GridSettings(store: FakeSettings()),
                                                                                 newID: UUID.init)),
                             fileName: "Waffle", now: { now }, timeZone: timeZone, sleep: sleep)
    }

    /// 내보낸 파일 이름은 앱의 파일 이름 · settings · 때 — 서로 덮어쓰지 않고 날짜순으로 선다. 때는 그곳의 시각이다.
    @Test
    func anExportIsNamedByTheAppAndTheMoment() throws {
        let seoul = try #require(TimeZone(identifier: "Asia/Seoul"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = seoul
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 24,
                                                                    hour: 9, minute: 5, second: 7)))
        #expect(makeSettings(now: date, timeZone: seoul).exportFileName() == "Waffle-settings-20261124-090507.plist")
        // 같은 때가 런던에서는 그날 자정을 갓 넘긴 시각이다.
        let london = try #require(TimeZone(identifier: "Europe/London"))
        #expect(makeSettings(now: date, timeZone: london).exportFileName() == "Waffle-settings-20261124-000507.plist")
    }

    @Test
    func theOutcomesAreTheDomainsAsTheScreensShowThem() async {
        let settings = makeSettings()
        #expect(settings.exportSettings(to: file) == .done)
        archive.refusal = .notASettingsFile
        #expect(await settings.importSettings(from: file) == .notASettingsFile)
        archive.refusal = .newerFormat
        #expect(await settings.importSettings(from: file) == .newerFormat)
        files.writeError = FileWriteFailure.outOfSpace
        #expect(settings.exportSettings(to: file) == .couldNotSave(.outOfSpace))
        files.writeError = FileWriteFailure.noPermission
        #expect(settings.exportSettings(to: file) == .couldNotSave(.noPermission))
        #expect(system.relaunches == 0)
        #expect(await settings.resetAllSettings())
        #expect(system.relaunches == 1)
        // 다시 실행하지 못하면 화면이 사용자에게 알린다.
        system.relaunchFailure = RelaunchFailure(domain: "NSCocoaErrorDomain", code: 4)
        #expect(await !settings.resetAllSettings())
        archive.refusal = nil
        files.contents[file] = Data("settings".utf8)
        #expect(await settings.importSettings(from: file) == .notRelaunched)
    }

    /// 시스템이 거절하면 거절했다고 말한다 — 스위치는 시스템이 쥔 값으로 돌아간다.
    @Test
    func aRefusedLoginItemSaysSo() {
        let settings = makeSettings()
        #expect(settings.setLaunchesAtLogin(true))
        #expect(settings.launchesAtLogin)
        system.refuses = true
        #expect(!settings.setLaunchesAtLogin(false))
        #expect(settings.launchesAtLogin)
    }

    /// 기다린 횟수를 세는 대역 — 정한 번째에 멈추면(누름이 끝나면) 거기서 끊긴다.
    private final class Waits: @unchecked Sendable {
        // @unchecked: one test at a time, on the main actor.
        var seen: [Duration] = []
        var cutAt: Int?
        func wait(_ duration: Duration) throws {
            seen.append(duration)
            if seen.count == cutAt { throw CancellationError() }
        }
    }

    /// 전부 초기화는 다섯을 다 세도록 누르고 있어야 한다 — 그 전에 떼면 아무것도 하지 않는다.
    @Test
    func aResetNeedsTheWholeHold() async {
        let waits = Waits()
        let settings = makeSettings(sleep: { try waits.wait($0) })
        var confirmed = 0
        let hold = settings.resetHold { confirmed += 1 }
        #expect(hold.seconds == 5 && hold.remaining == nil)
        await hold.hold()
        #expect(confirmed == 1 && hold.remaining == 0)
        #expect(waits.seen == Array(repeating: .seconds(1), count: 5))

        waits.seen = []
        waits.cutAt = 3
        await hold.hold()
        #expect(confirmed == 1 && hold.remaining == nil)
        #expect(waits.seen.count == 3)
    }
}
