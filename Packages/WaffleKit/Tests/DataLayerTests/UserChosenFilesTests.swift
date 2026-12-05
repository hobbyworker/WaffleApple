@testable import DataLayer
import Domain
import Foundation
import Testing

/// 사용자가 고른 파일 — 쓰지 못하면 그 까닭을 시스템의 문장이 아니라 이유 값으로 말한다.
struct UserChosenFilesTests {
    /// 실제로 막힌 폴더에 써 본다 — 권한이 없으면 "권한 없음"이다.
    @Test
    func aFolderThatRefusesIsNoPermission() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "UserChosenFilesTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: folder.path)
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: folder.path)
            try? FileManager.default.removeItem(at: folder)
        }
        #expect(throws: FileWriteFailure.noPermission) {
            try UserChosenFiles().write(Data("x".utf8), to: folder.appending(path: "settings.plist"))
        }
    }

    @Test
    func aWrittenFileReadsBack() throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "UserChosenFilesTests-\(UUID().uuidString).plist")
        defer { try? FileManager.default.removeItem(at: file) }
        try UserChosenFiles().write(Data("settings".utf8), to: file)
        #expect(UserChosenFiles().read(from: file) == Data("settings".utf8))
        // A file that isn't there reads as nothing — not as the system's error.
        #expect(UserChosenFiles().read(from: file.appendingPathExtension("missing")) == nil)
    }

    /// 시스템의 오류가 무엇을 뜻하는가 — 막힌 곳, 꽉 찬 디스크, 그 밖.
    @Test
    func theSystemsErrorsBecomeReasons() {
        #expect(UserChosenFiles.failure(CocoaError(.fileWriteNoPermission)) == .noPermission)
        #expect(UserChosenFiles.failure(CocoaError(.fileWriteVolumeReadOnly)) == .noPermission)
        #expect(UserChosenFiles.failure(CocoaError(.fileWriteOutOfSpace)) == .outOfSpace)
        #expect(UserChosenFiles.failure(CocoaError(.fileWriteUnknown)) == .other)
        #expect(UserChosenFiles.failure(URLError(.badURL)) == .other)
    }
}
