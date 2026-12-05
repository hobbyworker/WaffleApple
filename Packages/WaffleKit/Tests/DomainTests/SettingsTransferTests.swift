import Domain
import Foundation
import PortFakes
import Testing

/// 설정 내보내기 · 가져오기 · 초기화, 그리고 로그인 항목 — 무엇이 다시 실행을 부르고, 무엇이 아무것도 바꾸지 않는지.
@MainActor
struct SettingsTransferTests {
    private let archive = FakeArchive()
    private let files = FakeFiles()
    private let system = FakeSystem()
    private let file = URL(filePath: "/settings.plist")
    private let layouts = FakeLayouts()
    private var shortcuts: LayoutShortcuts {
        LayoutShortcuts(repository: layouts, hotkeys: FakeHotkeys(), settings: GridSettings(store: FakeSettings()), newID: UUID.init)
    }
    private var transfer: SettingsTransfer {
        SettingsTransfer(archive: archive, files: files, system: system, layouts: shortcuts)
    }

    @Test
    func exportWritesTheArchiveToTheFile() {
        #expect(transfer.export(to: file) == .done)
        #expect(files.contents[file] == archive.exported)
    }

    /// 내보낸 파일을 가져오면 다시 실행한다 — 설정 · 배치 · 단축키는 한 번 읽히므로.
    @Test
    func anImportRelaunches() async {
        let transfer = transfer
        #expect(transfer.export(to: file) == .done)
        #expect(await transfer.importSettings(from: file) == .done)
        #expect(archive.imported == [archive.exported])
        #expect(system.relaunches == 1)
    }

    /// 파일에는 사용자가 둔 것이 다 실린다 — 빠지는 부분이 없다.
    @Test
    func anExportCarriesEveryPart() {
        #expect(transfer.export(to: file) == .done)
        #expect(archive.exportedParts == [SettingsPart.allCases])
    }

    /// 가져오기는 파일이 싣는 부분을 통째로 바꾼다 — 합치지 않는다. 파일에 없는 값은 기본값으로 돌아간다.
    @Test
    func anImportReplacesEveryPartTheFileCarries() async {
        files.contents[file] = archive.exported
        #expect(await transfer.importSettings(from: file) == .done)
        #expect(archive.takenParts == [SettingsPart.allCases])
        #expect(archive.clearedParts == [SettingsPart.allCases])
    }

    /// 이 앱의 파일이 아니면 아무것도 바꾸지 않고 다시 실행하지도 않는다.
    @Test
    func aFileThatIsntThisAppsChangesNothingAndDoesntRelaunch() async {
        files.contents[file] = Data("other".utf8)
        archive.refusal = .notASettingsFile
        #expect(await transfer.importSettings(from: file) == .notASettingsFile)
        #expect(archive.imported.isEmpty)
        #expect(system.relaunches == 0)
    }

    /// 읽지 못하는 파일(권한 · 다른 앱이 쥔 것)은 아무것도 바꾸지 않고, 설정 파일이 아닌 것과 따로 그렇다고 말한다 — 다시
    /// 실행하지도 않는다.
    @Test
    func aFileThatCantBeReadChangesNothingAndSaysSo() async {
        #expect(await transfer.importSettings(from: URL(filePath: "/missing.plist")) == .couldNotRead)
        #expect(archive.imported.isEmpty)
        #expect(system.relaunches == 0)
    }

    @Test
    func aNewerFileIsRefused() async {
        files.contents[file] = Data("newer".utf8)
        archive.refusal = .newerFormat
        #expect(await transfer.importSettings(from: file) == .newerFormat)
        #expect(system.relaunches == 0)
    }

    /// 쓰지 못하면 그 이유를 값으로 건넨다 — 그것을 말로 바꾸는 것은 화면이다.
    @Test
    func aFileThatCantBeWrittenSaysWhy() {
        files.writeError = FileWriteFailure.noPermission
        #expect(transfer.export(to: file) == .couldNotSave(.noPermission))
        #expect(files.contents[file] == nil)
    }

    /// 이유는 그대로 건너간다 — 포트는 이유 말고는 던지지 못한다(`throws(FileWriteFailure)`).
    @Test
    func aWriteFailureKeepsItsReason() {
        for failure in [FileWriteFailure.noPermission, .outOfSpace, .other] {
            files.writeError = failure
            #expect(transfer.export(to: file) == .couldNotSave(failure))
        }
    }

    @Test
    func aResetClearsEverythingAndRelaunches() async {
        #expect(await transfer.resetAll() == nil)
        #expect(archive.removals == 1)
        #expect(system.relaunches == 1)
    }

    /// 새 사본이 뜨지 못한 가져오기 — 이 사본이 계속 돌므로 가져온 배치 목록을 다시 읽는다. 쥐고 있던 옛 목록이 새 목록을 덮지
    /// 않게.
    @Test
    func anImportTheRelaunchDidntFollowReadsTheLayoutsAgain() async {
        let shortcuts = shortcuts
        let transfer = SettingsTransfer(archive: archive, files: files, system: system, layouts: shortcuts)
        let failure = RelaunchFailure(domain: "NSCocoaErrorDomain", code: 4)
        system.relaunchFailure = failure
        let imported = Self.layout("가져온 배치")
        archive.onReplace = { [layouts] in layouts.saved = [imported] }   // 가져오기가 쓴 목록
        files.contents[file] = archive.exported

        #expect(await transfer.importSettings(from: file) == .notRelaunched(failure))
        #expect(shortcuts.all == [imported])
        shortcuts.setEnabled(false, id: imported.id)   // 앱이 계속 도는 동안 고쳐도
        #expect(layouts.saved.map(\.name) == ["가져온 배치"])
    }

    /// 새 사본이 뜨지 못한 초기화도 — 이 사본이 빈 목록을 다시 읽는다.
    @Test
    func aResetTheRelaunchDidntFollowReadsTheLayoutsAgain() async {
        layouts.saved = [Self.layout("왼쪽")]
        let shortcuts = shortcuts
        #expect(shortcuts.all.count == 1)
        let failure = RelaunchFailure(domain: "NSOSStatusErrorDomain", code: -10810)
        system.relaunchFailure = failure
        archive.onReplace = { [layouts] in layouts.saved = [] }   // 초기화가 비운 목록
        #expect(await SettingsTransfer(archive: archive, files: files, system: system, layouts: shortcuts).resetAll() == failure)
        #expect(shortcuts.all.isEmpty)
    }

    /// 새 사본이 뜨면 이 사본은 물러나므로 목록을 다시 읽을 일이 없다.
    @Test
    func aRelaunchThatStartedLeavesTheListAsItWas() async {
        let shortcuts = shortcuts
        let transfer = SettingsTransfer(archive: archive, files: files, system: system, layouts: shortcuts)
        archive.onReplace = { [layouts] in layouts.saved = [Self.layout("가져온 배치")] }
        files.contents[file] = archive.exported
        #expect(await transfer.importSettings(from: file) == .done)
        #expect(shortcuts.all.isEmpty)
    }

    private static func layout(_ name: String) -> LayoutShortcut {
        LayoutShortcut(id: UUID(), name: name, grid: GridSize(columns: 6, rows: 6),
                       area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6), isEnabled: true, isGlobal: true)
    }

    /// 시스템이 거절하면 거절했다고 말한다 — 스위치는 시스템이 쥔 값으로 돌아간다.
    @Test
    func theSystemHasTheLastWord() {
        let login = LaunchAtLogin(system: system)
        #expect(login.set(true))
        #expect(login.isOn)
        system.refuses = true
        #expect(!login.set(false))
        #expect(login.isOn)
    }
}
