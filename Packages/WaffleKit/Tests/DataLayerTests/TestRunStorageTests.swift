import AppKit
import Testing
import Domain
import PortFakes
@testable import DataLayer

/// 시험이 띄운 실행의 저장 — 시험의 도메인과 폴더는 켤 때마다 비고, 설정 창의 틀은 이 프로세스의 인자로만 "간직한 것이
/// 없다"고 알린다. 단축키와 로그인 항목은 메모리에만 두고 시스템에 넘기지 않으며, 방향은 이 프로세스의 인자에만 둔다.
@MainActor
struct TestRunStorageTests {
    private static var arguments: [String: Any] {
        UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
    }

    @Test
    func theTestsDomainStartsEmptyAndTheSettingsWindowsFrameIsSaidToBeNone() throws {
        let before = Self.arguments
        defer { UserDefaults.standard.setVolatileDomain(before, forName: UserDefaults.argumentDomain) }
        let name = TestRunStorage.name(for: "example.WaffleKit.DataLayerTests")
        #expect(name == "example.WaffleKit.DataLayerTests.tests")
        let earlier = try #require(UserDefaults(suiteName: name))
        earlier.set(7, forKey: "left.over")

        let defaults = TestRunStorage.emptiedDefaults(name)
        #expect(defaults.object(forKey: "left.over") == nil)
        #expect(Self.arguments["NSWindow Frame com_apple_SwiftUI_Settings_window"] as? String == "")
        defaults.removePersistentDomain(forName: name)
    }

    /// 시험의 폴더는 비워서 그 이름을 내주고, 앱 자신의 폴더는 건드리지 않는다 — 시험의 로그 책이 비워진 설정을 보고
    /// 찾은 로그를 지우므로, 앱의 폴더를 내주면 시험이 개발자의 로그를 지운다.
    @Test
    func theTestsFolderIsEmptiedAndTheAppsOwnIsLeftAlone() throws {
        let support = FileManager.default.temporaryDirectory.appending(path: "TestRunStorageTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: support) }
        let name = TestRunStorage.name(for: "example.app")
        let testsLog = support.appending(path: name).appending(path: "developer-log.jsonl")
        let appsLog = support.appending(path: "example.app").appending(path: "developer-log.jsonl")
        for log in [testsLog, appsLog] {
            try FileManager.default.createDirectory(at: log.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("kept".utf8).write(to: log)
        }

        #expect(TestRunStorage.emptiedFolder(name, in: support) == name)
        #expect(!FileManager.default.fileExists(atPath: testsLog.deletingLastPathComponent().path))
        #expect(try Data(contentsOf: appsLog) == Data("kept".utf8))
    }

    /// 시험의 실행은 방향을 이 프로세스의 인자에만 둔다 — 꺼짐도 꺼짐으로 적어, 앱의 설정에 남은 값을 읽지 않는다. 다음
    /// 실행의 언어는 시험의 도메인에, 로그인 항목은 메모리에 둔다.
    @Test
    func aTestsLaunchKeepsItsPlaceInMacOSApartFromTheUsers() {
        let before = Self.arguments
        defer { UserDefaults.standard.setVolatileDomain(before, forName: UserDefaults.argumentDomain) }
        withScratchDefaults { defaults, name in
            let system = TestRunAppSystem(defaults: defaults)
            system.setRightToLeftLayout(true)
            #expect(Self.arguments["AppleTextDirection"] as? Bool == true)
            system.setRightToLeftLayout(false)
            #expect(Self.arguments["AppleTextDirection"] as? Bool == false)
            #expect(defaults.persistentDomain(forName: name)?["AppleTextDirection"] == nil)

            system.setPreferredLanguages(["ar"])
            #expect(defaults.persistentDomain(forName: name)?["AppleLanguages"] as? [String] == ["ar"])
            #expect(Self.arguments["AppleLanguages"] as? [String] == before["AppleLanguages"] as? [String])

            #expect(!system.launchesAtLogin)
            #expect(system.setLaunchesAtLogin(true))
            #expect(system.launchesAtLogin)
        }
    }

    @Test
    func hotkeysInMemoryKeepAndMatchWithoutTheSystem() {
        let hotkeys = HotkeysInMemory()
        let keys = Hotkey(keyCode: 5, modifiers: 6144)   // ⌃⌥G in Carbon's numbers
        hotkeys.setKeys(keys, in: .gridPanel)
        #expect(hotkeys.keys(in: .gridPanel) == keys)
        let press = KeyPress(keyCode: 5, modifierFlags: NSEvent.ModifierFlags([.control, .option]).rawValue)
        #expect(hotkeys.keys(in: .gridPanel, match: press))
        #expect(!hotkeys.keys(in: .layoutDraft, match: press))
        hotkeys.copyKeys(from: .gridPanel, to: .layoutDraft)
        #expect(hotkeys.keys(in: .layoutDraft) == keys)
        hotkeys.clearKeys(in: .gridPanel)
        #expect(hotkeys.keys(in: .gridPanel) == nil)
        #expect(hotkeys.isAvailable(keys))
    }
}
