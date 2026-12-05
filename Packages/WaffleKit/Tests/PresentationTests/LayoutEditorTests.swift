import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 설정 ▸ 단축키의 편집기 — 저장할 수 있는가, 격자를 바꾸면 영역이 비는가, 녹음한 키가 어디로 가는가.
@MainActor
struct LayoutEditorTests {
    private let hotkeys = FakeHotkeys()
    private let repository = FakeLayouts()

    private func makeStore() -> LayoutShortcutStore {
        LayoutShortcutStore(shortcuts: LayoutShortcuts(repository: repository, hotkeys: hotkeys,
                                                       settings: GridSettings(store: FakeSettings()),
                                                       newID: UUID.init))
    }

    /// 새 배치는 영역이 비어 있고, 이름과 영역이 다 있어야 저장할 수 있다. 이름은 앞뒤의 빈칸을 뺀 것이다.
    @Test
    func aNewLayoutNeedsANameAndAnArea() throws {
        let store = makeStore()
        let editor = store.newLayoutEditor()
        #expect(editor.isNew && editor.area == nil && !editor.canSave)
        editor.name = "  왼쪽  "
        #expect(!editor.canSave)
        editor.area = CellArea(column: 0, row: 0, columnSpan: 3, rowSpan: 6)
        #expect(editor.canSave)
        editor.name = "   "
        #expect(!editor.canSave)
        #expect(editor.save() == nil && repository.saved.isEmpty)

        editor.name = " 왼쪽 "
        let saved = try #require(editor.save())
        #expect(saved.name == "왼쪽")
        #expect(repository.saved.map(\.name) == ["왼쪽"])
        #expect(store.editor(for: saved.id)?.isNew == false)
    }

    /// 격자를 바꾸면 고른 영역은 뜻이 없어진다 — 비운다. 같은 격자로 다시 두면 그대로다.
    @Test
    func aDifferentGridClearsTheArea() {
        let editor = makeStore().newLayoutEditor()
        editor.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        editor.setColumns(editor.grid.columns)
        #expect(editor.area != nil)
        editor.setColumns(editor.grid.columns + 1)
        #expect(editor.area == nil)
        editor.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        editor.setRows(editor.grid.rows + 1)
        #expect(editor.area == nil)
    }

    /// 녹음은 임시 칸에 하고 Save 가 배치로 옮긴다. Cancel 은 버린다.
    @Test
    func recordedKeysReachTheLayoutOnlyOnSave() throws {
        let store = makeStore()
        let keys = ShortcutKeys(keyCode: 12, modifiers: 256)
        let editor = store.newLayoutEditor()
        editor.begin()
        editor.record(keys)
        #expect(editor.recordedKeys == keys)
        editor.cancel()
        #expect(editor.recordedKeys == nil && hotkeys.stored[.layout(editor.id)] == nil)

        editor.begin()
        editor.record(keys)
        editor.name = "위"
        editor.area = CellArea(column: 0, row: 0, columnSpan: 6, rowSpan: 3)
        let saved = try #require(editor.save())
        #expect(store.keys(of: saved.id) == keys)
        #expect(editor.recordedKeys == nil)
    }
}
