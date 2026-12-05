@testable import DataLayer
import Domain
import Foundation
import Testing

/// 개발자 로그의 파일 — JSON 줄, ISO 8601 의 시각, 읽지 못하는 줄은 건너뛴다 — 과 사용자가 저장하는 사본.
@MainActor
struct DeveloperLogFileTests {
    private static let seoul = TimeZone(identifier: "Asia/Seoul")!
    private static let heading = DeveloperLogCopyHeading(
        app: "Waffle", version: "1.2.3", build: "45", bundleIdentifier: "com.example.Waffle",
        system: OperatingSystemVersion(majorVersion: 27, minorVersion: 2, patchVersion: 0))

    /// A folder of its own under the temporary directory, removed when the test ends.
    private static func withFolder(_ body: (URL) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "DeveloperLogFileTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try body(folder)
    }

    private static func log(in folder: URL, timeZone: TimeZone = seoul) -> DeveloperLogFile {
        DeveloperLogFile(fileURL: folder.appending(path: "developer-log.jsonl"), timeZone: timeZone, heading: heading)
    }

    /// 저장한 사본은 UTF-8 글 — 첫 줄, 그다음 한 줄에 하나씩: 사용자의 시간대의 시각, 빈칸 둘, 글. 줄마다 줄바꿈으로 끝난다.
    @Test
    func aCopyIsTheHeadingThenALinePerEntryAsUTF8() throws {
        try Self.withFolder { folder in
            let copy = folder.appending(path: "Waffle-log.txt")
            let entries = [DeveloperLogEntry(timestamp: Date(timeIntervalSince1970: 1_764_032_400), message: "격자 6×6"),
                           DeveloperLogEntry(timestamp: Date(timeIntervalSince1970: 1_764_032_409), message: "  spaced  ")]

            try Self.log(in: folder).saveCopy(entries, to: copy)

            #expect(try Data(contentsOf: copy)
                    == Data(("Waffle 1.2.3 (45) · com.example.Waffle · macOS 27.2\n"
                             + "2025-11-25 10:00:00  격자 6×6\n2025-11-25 10:00:09    spaced  \n").utf8))
            #expect(Self.log(in: folder).copyFileExtension == "txt")
        }
    }

    /// 첫 줄은 빌드와 그것이 도는 macOS 를 댄다. 번들이 대지 않는 것은 빼고, 패치 판은 0 이 아닐 때만 쓴다.
    @Test
    func theHeadingNamesTheBuildAndTheSystem() {
        let system = { (major: Int, minor: Int, patch: Int) in
            OperatingSystemVersion(majorVersion: major, minorVersion: minor, patchVersion: patch)
        }
        #expect(DeveloperLogCopyHeading(app: "Waffle", version: "1.0.0", build: "2",
                                        bundleIdentifier: "com.example.Waffle.direct", system: system(27, 2, 1)).line
                == "Waffle 1.0.0 (2) · com.example.Waffle.direct · macOS 27.2.1")
        #expect(DeveloperLogCopyHeading(app: "Waffle", version: "", build: "", bundleIdentifier: "",
                                        system: system(14, 0, 0)).line
                == "Waffle · macOS 14.0")
    }

    @Test
    func aCopyThatCantBeWrittenIsAFailure() throws {
        try Self.withFolder { folder in
            let nowhere = folder.appending(path: "missing/folder/log.txt")
            #expect(throws: FileWriteFailure.self) {
                try Self.log(in: folder).saveCopy([DeveloperLogEntry(timestamp: .distantPast, message: "x")], to: nowhere)
            }
        }
    }

    @Test
    func appendsLoadsAndClears() throws {
        try Self.withFolder { folder in
            let log = Self.log(in: folder)
            let time = Date(timeIntervalSince1970: 1_700_000_000)

            log.append([DeveloperLogEntry(timestamp: time, message: "one")], keepingLast: 100)
            log.append([DeveloperLogEntry(timestamp: time, message: "two")], keepingLast: 100)
            #expect(log.load().map(\.message) == ["one", "two"])
            #expect(log.load().first?.timestamp == time)

            let text = try String(contentsOf: folder.appending(path: "developer-log.jsonl"), encoding: .utf8)
            #expect(text.hasPrefix(#"{"#))
            #expect(text.contains("2023-11-14T22:13:20Z"))

            log.clear()
            #expect(log.load().isEmpty)
            #expect(!FileManager.default.fileExists(atPath: folder.appending(path: "developer-log.jsonl").path))
        }
    }

    /// 한도를 넘으면 최근 줄만 — 남은 것이 오래된 것부터 빠지고, 한도보다 긴 묶음은 제 최근 줄만 남긴다.
    @Test
    func onlyTheLatestLinesAreKept() throws {
        try Self.withFolder { folder in
            let log = Self.log(in: folder)
            let entries = { (names: [String]) in names.map { DeveloperLogEntry(timestamp: .distantPast, message: $0) } }

            log.append(entries(["1", "2"]), keepingLast: 3)
            log.append(entries(["3"]), keepingLast: 3)
            #expect(log.load().map(\.message) == ["1", "2", "3"])

            log.append(entries(["4", "5"]), keepingLast: 3)
            #expect(log.load().map(\.message) == ["3", "4", "5"])

            log.append(entries(["6", "7", "8", "9"]), keepingLast: 3)
            #expect(log.load().map(\.message) == ["7", "8", "9"])
            let text = try String(contentsOf: folder.appending(path: "developer-log.jsonl"), encoding: .utf8)
            #expect(text.split(separator: "\n").count == 3)
            #expect(text.hasSuffix("\n"))
        }
    }

    /// 있지만 읽지 못하는 파일 위에는 쓰지 않는다 — 한도를 넘는 묶음도, 끝에 붙일 묶음도 버리고 파일은 그대로다(윈도우와 같다).
    @Test
    func aFileThatCantBeReadIsntWrittenOver() throws {
        try Self.withFolder { folder in
            let file = folder.appending(path: "developer-log.jsonl")
            let log = Self.log(in: folder)
            let entries = { (names: [String]) in names.map { DeveloperLogEntry(timestamp: .distantPast, message: $0) } }
            log.append(entries(["1", "2", "3"]), keepingLast: 3)
            let before = try Data(contentsOf: file)

            try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: file.path)
            defer { try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: file.path) }
            #expect(log.load().isEmpty)
            log.append(entries(["4", "5", "6", "7"]), keepingLast: 3)
            log.append(entries(["8"]), keepingLast: 10)

            try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: file.path)
            #expect(try Data(contentsOf: file) == before)
        }
    }

    @Test
    func aMalformedLineIsSkipped() throws {
        try Self.withFolder { folder in
            let lines = #"""
            {"timestamp":"2023-11-14T22:13:20Z","message":"kept"}
            {"timestamp":"2023-11-14T22:13
            {"timestamp":"2023-11-14T22:13:21Z","message":"also kept"}
            """#
            try Data(lines.utf8).write(to: folder.appending(path: "developer-log.jsonl"))

            #expect(Self.log(in: folder).load().map(\.message) == ["kept", "also kept"])
        }
    }
}
