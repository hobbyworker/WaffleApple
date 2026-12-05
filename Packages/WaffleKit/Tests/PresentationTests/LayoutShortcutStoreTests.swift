import Domain
import Foundation
import Observation
import PortFakes
import Testing
import Presentation

/// 설정 ▸ 단축키의 목록 — Domain 의 배치 목록을 그대로 비추고, 고칠 때마다 다시 그린다. 규칙(지우면 키도,
/// 새 배치의 격자)은 Domain 의 것이고 그 테스트가 본다.
@MainActor
struct LayoutShortcutStoreTests {
    private let hotkeys = FakeHotkeys()

    private func makeLayout(_ name: String, isEnabled: Bool = true) -> LayoutShortcut {
        LayoutShortcut(id: UUID(), name: name, grid: GridSize(columns: 6, rows: 4),
                       area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4), isEnabled: isEnabled, isGlobal: true)
    }

    private func makeStore(_ layouts: [LayoutShortcut]) -> (LayoutShortcutStore, FakeLayouts) {
        let repository = FakeLayouts(layouts)
        let shortcuts = LayoutShortcuts(repository: repository, hotkeys: hotkeys, settings: GridSettings(store: FakeSettings()),
                                        newID: UUID.init)
        return (LayoutShortcutStore(shortcuts: shortcuts), repository)
    }

    /// 화면이 고친 배치는 그대로 Domain 의 배치가 된다 — 이름 · 격자 · 영역 · 두 스위치.
    @Test
    func anEditedLayoutIsSavedAsItWasEdited() throws {
        let layout = makeLayout("왼쪽")
        let (store, repository) = makeStore([layout])
        var edited = try #require(store.layout(id: layout.id))
        edited.name = "가운데"
        edited.grid = GridDimensions(columns: 10, rows: 9)
        edited.area = CellArea(column: 3, row: 2, columnSpan: 4, rowSpan: 5)
        edited.isGlobal = false
        store.save(edited)
        #expect(repository.saved == [LayoutShortcut(id: layout.id, name: "가운데", grid: GridSize(columns: 10, rows: 9),
                                                     area: GridArea(column: 3, row: 2, columnSpan: 4, rowSpan: 5),
                                                     isEnabled: true, isGlobal: false)])
        #expect(store.layouts == [edited])
    }

    /// 녹음 칸은 누가 이미 가진 조합을 받지 않는다 — 패널의 칸은 그 조합을 가진 배치를, 편집기는 패널이나 다른 배치를 댄다.
    /// macOS 나 다른 앱이 가진 것도 받지 않는다. 제 것은 다시 녹음해도 된다.
    @Test
    func aRecorderIsToldWhoHasTheKeysAlready() {
        let left = makeLayout("왼쪽")
        let keys = ShortcutKeys(keyCode: 123, modifiers: 6144)
        hotkeys.stored[.layout(left.id)] = Hotkey(keyCode: 123, modifiers: 6144)
        let (store, _) = makeStore([left])
        #expect(store.panelKeysProblem(keys) == .layout(name: "왼쪽"))
        #expect(store.editor(for: left.id)?.keysProblem(keys) == nil)
        #expect(store.newLayoutEditor().keysProblem(keys) == .layout(name: "왼쪽"))

        store.setPanelKeys(ShortcutKeys(keyCode: 5, modifiers: 6144))
        #expect(store.editor(for: left.id)?.keysProblem(ShortcutKeys(keyCode: 5, modifiers: 6144)) == .gridPanel)
        #expect(store.panelKeysProblem(ShortcutKeys(keyCode: 5, modifiers: 6144)) == nil)

        hotkeys.takenElsewhere = [Hotkey(keyCode: 49, modifiers: 256)]
        #expect(store.panelKeysProblem(ShortcutKeys(keyCode: 49, modifiers: 256)) == .otherApp)
        #expect(store.newLayoutEditor().keysProblem(ShortcutKeys(keyCode: 49, modifiers: 256)) == .otherApp)
    }

    /// 목록은 고칠 때마다 따라온다 — 끄기, 옮기기, 지우기.
    @Test
    func theListFollowsEveryChange() {
        let a = makeLayout("A"), b = makeLayout("B")
        let (store, _) = makeStore([a, b])
        store.setEnabled(false, id: a.id)
        #expect(store.layouts.map(\.isEnabled) == [false, true])
        store.move(fromOffsets: IndexSet(integer: 1), toOffset: 0)
        #expect(store.layouts.map(\.name) == ["B", "A"])
        store.delete(id: b.id)
        #expect(store.layouts.map(\.name) == ["A"])
    }

    /// 키만 바꾸고 저장해도 그 줄을 다시 그린다 — 줄이 읽는 키 글자가 바뀌었다.
    @Test
    func aRowRedrawsWhenOnlyItsKeysChanged() throws {
        let layout = makeLayout("왼쪽")
        let (store, _) = makeStore([layout])
        let item = try #require(store.layout(id: layout.id))
        let redrawn = Flag()
        withObservationTracking {
            _ = store.layouts
            _ = store.keys(of: layout.id)
        } onChange: { redrawn.isRaised = true }
        store.record(Self.left)
        store.keepRecordedKeys(for: layout.id)
        store.save(item)
        #expect(redrawn.isRaised)
        #expect(store.keys(of: layout.id) == Self.left)
    }

    /// ⌃⌥← — 녹음 칸이 건네는 대로.
    private static let left = ShortcutKeys(keyCode: 123, modifiers: 6144)

    /// 녹음 칸은 가진 키를 보이고, 녹음한 것은 그 자리에서 다시 보인다 — 패널의 것은 곧바로 패널의 키가 된다.
    @Test
    func theRecordersShowTheKeysAsKept() {
        let layout = makeLayout("왼쪽")
        let (store, _) = makeStore([layout])
        #expect(store.panelKeys == nil)
        store.setPanelKeys(Self.left)
        #expect(store.panelKeys == Self.left)
        #expect(hotkeys.stored[.gridPanel] == Hotkey(keyCode: 123, modifiers: 6144))

        hotkeys.stored[.layout(layout.id)] = Hotkey(keyCode: 123, modifiers: 6144)
        store.beginRecordingKeys(for: layout.id)
        #expect(store.recordedKeys == Self.left)
        store.record(nil)
        #expect(store.recordedKeys == nil)
        store.discardRecordedKeys()
        #expect(store.keys(of: layout.id) == Self.left)
    }

    /// New… 가 여는 배치와, 이름 칸에서 저장될 이름.
    @Test
    func newLayoutsAndNamesComeFromTheDomain() {
        let (store, _) = makeStore([])
        let new = store.newLayout()
        #expect(new.name.isEmpty && new.isEnabled && new.isGlobal && new.area == new.grid.everything)
        #expect(store.name(from: "  왼쪽 ") == "왼쪽")
        #expect(store.name(from: "   ") == nil)
    }
}

/// Raised by an observation's `onChange`, which may be called from any thread — here, the main one.
private final class Flag: @unchecked Sendable {
    var isRaised = false
}
