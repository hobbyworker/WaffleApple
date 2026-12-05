import Domain
import Foundation
import PortFakes
import Testing

/// 개발자 로그의 규칙 — 개발자 모드를 켠 동안만 남기고, 최근 줄만 두고, 끄면 지운다. 켠 동안 남은 로그는 모드가 꺼진 채 다시
/// 읽을 때 지운다.
@MainActor
struct DeveloperLogBookTests {
    private static func entries(_ messages: String...) -> [DeveloperLogEntry] {
        messages.map { DeveloperLogEntry(timestamp: .distantPast, message: $0) }
    }

    private static func settings(developerMode: Bool? = nil) -> FakeSettings {
        let settings = FakeSettings()
        if let developerMode { settings.set(developerMode, for: .developerMode) }
        return settings
    }

    @Test
    func developerModeIsOffUntilTurnedOn() {
        let book = DeveloperLogBook(store: FakeDeveloperLogStore(), settings: Self.settings())
        #expect(!book.isRecording)
    }

    @Test
    func nothingIsKeptWhileOff() {
        let store = FakeDeveloperLogStore()
        let book = DeveloperLogBook(store: store, settings: Self.settings())

        book.append(Self.entries("dropped"))

        #expect(store.stored.isEmpty)
        #expect(store.lastLimit == nil)
    }

    @Test
    func linesAreKeptWhileOnUpToTheCapacity() {
        let store = FakeDeveloperLogStore()
        let book = DeveloperLogBook(store: store, settings: Self.settings(developerMode: true), capacity: 2)

        book.append(Self.entries("1", "2", "3"))

        #expect(store.stored.map(\.message) == ["2", "3"])
        #expect(store.lastLimit == 2)
        #expect(DeveloperLogBook(store: store, settings: Self.settings()).capacity == 10_000)
    }

    @Test
    func turningItOffDeletesWhatWasKept() {
        let store = FakeDeveloperLogStore(Self.entries("kept"))
        let settings = Self.settings(developerMode: true)
        let book = DeveloperLogBook(store: store, settings: settings)

        book.setRecording(false)

        #expect(settings.bool(.developerMode) == false)
        #expect(store.stored.isEmpty)

        book.setRecording(true)
        #expect(book.isRecording)
    }

    /// 가져오기나 초기화는 스위치를 거치지 않고 개발자 모드를 끈다 — 다음에 읽을 때 남은 로그를 지운다.
    @Test
    func aLogLeftWithDeveloperModeOffGoesWhenRead() {
        let store = FakeDeveloperLogStore(Self.entries("left"))
        let book = DeveloperLogBook(store: store, settings: Self.settings())

        #expect(book.load().isEmpty)
        #expect(store.stored.isEmpty)
    }

    @Test
    func readingHandsTheLatestLines() {
        let store = FakeDeveloperLogStore(Self.entries("1", "2", "3"))
        let book = DeveloperLogBook(store: store, settings: Self.settings(developerMode: true), capacity: 2)

        #expect(book.load().map(\.message) == ["2", "3"])
    }
}
