import Domain
import Foundation
import PortFakes
import Testing

/// 배치 목록 — 스위치와 끌어서 순서 바꾸기는 저장되고, 배치의 키는 배치와 따로 배치 id 의 칸에 있다. 지우면 키도 간다.
@MainActor
struct LayoutShortcutsTests {
    private let store = FakeSettings()

    private func makeLayout(_ name: String, isEnabled: Bool = true, isGlobal: Bool = true) -> LayoutShortcut {
        LayoutShortcut(id: UUID(), name: name, grid: GridSize(columns: 6, rows: 4),
                       area: GridArea(column: 0, row: 0, columnSpan: 3, rowSpan: 4),
                       isEnabled: isEnabled, isGlobal: isGlobal)
    }

    private func makeShortcuts(_ repository: FakeLayouts, hotkeys: FakeHotkeys = FakeHotkeys(),
                               newID: @escaping () -> UUID = UUID.init) -> LayoutShortcuts {
        LayoutShortcuts(repository: repository, hotkeys: hotkeys, settings: GridSettings(store: store), newID: newID)
    }

    @Test
    func theSwitchTurnsALayoutOffAndBackOnAndSavesIt() {
        let layout = makeLayout("왼쪽")
        let repository = FakeLayouts([layout])
        let shortcuts = makeShortcuts(repository)

        shortcuts.setEnabled(false, id: layout.id)
        #expect(shortcuts.layout(id: layout.id)?.isEnabled == false)
        #expect(repository.saved.first?.isEnabled == false)

        shortcuts.setEnabled(true, id: layout.id)
        #expect(repository.saved.first?.isEnabled == true)
    }

    @Test
    func theOrderIsKept() {
        let layouts = [makeLayout("A"), makeLayout("B", isEnabled: false), makeLayout("C")]
        let repository = FakeLayouts(layouts)
        let shortcuts = makeShortcuts(repository)

        shortcuts.move(fromOffsets: IndexSet(integer: 2), toOffset: 0)   // C 를 맨 위로
        #expect(shortcuts.all.map(\.name) == ["C", "A", "B"])
        #expect(repository.saved == [layouts[2], layouts[0], layouts[1]])

        // 목록의 끌기는 "옮기기 전 목록"의 자리를 준다 — 맨 아래로는 count 다.
        shortcuts.move(fromOffsets: IndexSet(integer: 0), toOffset: 3)   // C 를 맨 아래로
        #expect(shortcuts.all.map(\.name) == ["A", "B", "C"])
        shortcuts.move(fromOffsets: IndexSet(integer: 0), toOffset: 2)   // A 를 B 뒤로
        #expect(shortcuts.all.map(\.name) == ["B", "A", "C"])
    }

    /// 고쳐 저장하면 제자리에서 바뀌고, 새 배치는 끝에 붙는다.
    @Test
    func savingAgainReplacesItInItsPlace() {
        let layout = makeLayout("왼쪽")
        let repository = FakeLayouts([layout])
        let shortcuts = makeShortcuts(repository)
        var edited = layout
        edited.name = "가운데"
        edited.grid = GridSize(columns: 10, rows: 9)
        edited.area = GridArea(column: 3, row: 2, columnSpan: 4, rowSpan: 5)
        edited.isGlobal = false
        shortcuts.save(edited)
        #expect(repository.saved == [edited])
        let added = makeLayout("오른쪽")
        shortcuts.save(added)
        #expect(repository.saved == [edited, added])
    }

    /// 읽지 못하는 것을 남긴 목록은 읽을 수 있는 것만 보이고, 처음 다시 쓰기 전에 남긴 목록을 옆에 둔다 — 한 번, 그렇다고 알리며
    /// (개발자 로그). 다 읽히는 목록은 옆에 두지 않는다.
    @Test
    func whatCantBeReadIsKeptAsideBeforeTheListIsWrittenOver() {
        let layout = makeLayout("왼쪽")
        let repository = FakeLayouts([layout], unreadable: true)
        let shortcuts = makeShortcuts(repository)
        var keptAside = 0
        shortcuts.onKeptAside = { keptAside += 1 }
        #expect(shortcuts.all == [layout])
        shortcuts.setEnabled(false, id: layout.id)
        shortcuts.save(makeLayout("오른쪽"))
        #expect(repository.steps == [.keepAside, .save, .save])
        #expect(keptAside == 1)

        let readable = FakeLayouts([layout])
        makeShortcuts(readable).delete(id: layout.id)
        #expect(readable.steps == [.save])
    }

    /// 새 배치는 마지막으로 저장한 배치의 격자 위에서, 그 전체를 덮고, 켜진 전역 배치로 시작한다 — 저장한 적이 없으면
    /// 설정 ▸ 격자의 격자.
    @Test
    func aNewLayoutStartsOnTheGridOfTheOneSavedLast() {
        let repository = FakeLayouts([])
        let given = UUID()
        let shortcuts = makeShortcuts(repository, newID: { given })
        #expect(shortcuts.newLayout().grid == GridSize(columns: 6, rows: 6))
        let added = makeLayout("오른쪽")
        shortcuts.save(added)
        let next = shortcuts.newLayout()
        #expect(next.grid == added.grid && next.area == added.grid.everything)
        // Its id is the one the composition root's source gives.
        #expect(next.name.isEmpty && next.isEnabled && next.isGlobal && next.id == given)
    }

    /// 남긴 배치에 스위치가 없으면 새 배치처럼 켜지고 전역이다. 이름이 없으면 빈칸.
    @Test
    func aKeptLayoutMissingASwitchIsOnAndGlobal() {
        let id = UUID()
        let grid = GridSize(columns: 4, rows: 2)
        let area = GridArea(column: 1, row: 0, columnSpan: 2, rowSpan: 2)
        #expect(LayoutShortcut.kept(id: id, name: nil, grid: grid, area: area, isEnabled: nil, isGlobal: nil)
                == LayoutShortcut(id: id, name: "", grid: grid, area: area, isEnabled: true, isGlobal: true))
        #expect(LayoutShortcut.kept(id: id, name: "왼쪽", grid: grid, area: area, isEnabled: false, isGlobal: false)
                == LayoutShortcut(id: id, name: "왼쪽", grid: grid, area: area, isEnabled: false, isGlobal: false))
    }

    /// 남긴 자리에 id 가 없으면 그 모서리와 차례의 id 를 받는다 — 같은 목록은 읽을 때마다 같은 정체다. 목록의 다른 자리가 이미
    /// 가진 id 는 건너뛴다. id 가 있는 자리는 그대로다.
    @Test
    func aKeptPlaceWithoutAnIdTakesItsTurnsID() throws {
        let id = UUID()
        let grid = GridSize(columns: 2, rows: 2)
        let kept: [(id: UUID?, grid: GridSize, area: GridArea)] = [(nil, grid, grid.everything), (id, grid, grid.everything)]
        let items = ScreenSpot.left.keptItems(kept)
        #expect(items.map(\.id.uuidString) == ["E0000000-0000-4000-8000-000300000000", id.uuidString])
        #expect(ScreenSpot.left.keptItems(kept) == items)
        #expect(ScreenSpot.right.keptItems(kept).first?.id.uuidString == "E0000000-0000-4000-8000-000400000000")

        let taken = try #require(UUID(uuidString: "E0000000-0000-4000-8000-000300000001"))
        let crowded = ScreenSpot.left.keptItems([(taken, grid, grid.everything), (nil, grid, grid.everything),
                                                 (nil, grid, grid.everything)])
        #expect(crowded.map(\.id.uuidString) == ["E0000000-0000-4000-8000-000300000001", "E0000000-0000-4000-8000-000300000002",
                                                 "E0000000-0000-4000-8000-000300000003"])
    }

    /// 배치의 이름은 앞뒤 공백 없이 — 남는 것이 없으면 이름이 아니다.
    @Test
    func aLayoutsNameIsWhatWasTypedWithoutTheSpaceAroundIt() {
        #expect(LayoutShortcuts.name(from: "  왼쪽 절반 \n") == "왼쪽 절반")
        #expect(LayoutShortcuts.name(from: " \n\t") == nil)
        #expect(LayoutShortcuts.name(from: "") == nil)
    }

    /// ⌃⌥← 와 ⌃⌥→ — 키 코드와 수식 키는 단축키 서비스의 수다. Domain 은 읽지 않고 건네기만 한다.
    private static let left = Hotkey(keyCode: 123, modifiers: 6144)
    private static let right = Hotkey(keyCode: 124, modifiers: 6144)

    /// 누가 그 조합을 이미 가졌는가 — 패널의 단축키, 다른 배치(이름으로, 꺼졌든 패널 전용이든), 또는 macOS 나 다른 앱(단축키
    /// 서비스가 알 수 있는 만큼). 제 것과는 겹치지 않는다. 앱의 메뉴가 가진 것은 녹음 칸이 묻는다.
    @Test
    func whoHasAShortcutAlready() {
        let top = makeLayout("위", isEnabled: false)
        let hotkeys = FakeHotkeys()
        hotkeys.stored[.layout(top.id)] = Self.left
        let shortcuts = makeShortcuts(FakeLayouts([top]), hotkeys: hotkeys)
        #expect(shortcuts.conflict(for: Self.left, owner: .gridPanel) == .layout(name: "위"))
        #expect(shortcuts.conflict(for: Self.left, owner: .layout(top.id)) == nil)

        hotkeys.stored[.layout(top.id)] = nil
        shortcuts.panelKeys = Self.left
        #expect(shortcuts.conflict(for: Self.left, owner: .layout(top.id)) == .gridPanel)
        #expect(shortcuts.conflict(for: Self.left, owner: .gridPanel) == nil)
        #expect(shortcuts.conflict(for: Self.right, owner: .layout(UUID())) == nil)

        hotkeys.takenElsewhere = [Self.right]
        #expect(shortcuts.conflict(for: Self.right, owner: .layout(top.id)) == .otherApp)
        #expect(shortcuts.conflict(for: Self.right, owner: .gridPanel) == .otherApp)
    }

    /// 편집기는 배치의 키를 임시 칸에 옮겨 녹음하고, 저장하면 배치로, 취소하면 그대로 둔다. 배치를 지우면 그 키도 간다.
    @Test
    func aLayoutIsSavedWithItsKeysAndDeletedWithThem() {
        let layout = makeLayout("왼쪽")
        let hotkeys = FakeHotkeys()
        hotkeys.stored[.layout(layout.id)] = Self.left
        let shortcuts = makeShortcuts(FakeLayouts([layout]), hotkeys: hotkeys)

        shortcuts.beginRecordingKeys(for: layout.id)
        #expect(shortcuts.recordedKeys == Self.left)
        shortcuts.record(Self.right)
        #expect(hotkeys.stored[.layoutDraft] == Self.right)
        shortcuts.discardRecordedKeys()
        #expect(shortcuts.recordedKeys == nil)
        #expect(shortcuts.keys(of: layout.id) == Self.left)

        shortcuts.beginRecordingKeys(for: layout.id)
        shortcuts.record(Self.right)
        shortcuts.keepRecordedKeys(for: layout.id)
        #expect(shortcuts.keys(of: layout.id) == Self.right)
        #expect(hotkeys.stored[.layoutDraft] == nil)

        shortcuts.delete(id: layout.id)
        #expect(shortcuts.keys(of: layout.id) == nil)
        #expect(shortcuts.all.isEmpty)
    }

    /// 패널의 단축키는 녹음하는 대로 그 칸의 것이 된다 — 비우면 메뉴 막대에서만 연다.
    @Test
    func thePanelsKeysAreKeptAsRecorded() {
        let hotkeys = FakeHotkeys()
        let shortcuts = makeShortcuts(FakeLayouts([]), hotkeys: hotkeys)
        #expect(shortcuts.panelKeys == nil)
        shortcuts.panelKeys = Self.left
        #expect(hotkeys.stored[.gridPanel] == Self.left)
        #expect(shortcuts.panelKeys == Self.left)
        shortcuts.panelKeys = nil
        #expect(hotkeys.stored[.gridPanel] == nil)
    }

    /// 열린 패널에서 누른 키는 켜져 있는, 패널 전용 배치만 찾는다.
    @Test
    func thePanelRunsOnlyEnabledPanelOnlyLayouts() {
        let global = makeLayout("전역")
        let off = makeLayout("꺼짐", isEnabled: false, isGlobal: false)
        let panelOnly = makeLayout("패널", isGlobal: false)
        let press = KeyPress(keyCode: 123, modifierFlags: 0x40000)
        let hotkeys = FakeHotkeys()
        for layout in [global, off, panelOnly] { hotkeys.stored[.layout(layout.id)] = FakeHotkeys.keys(of: press) }
        let shortcuts = makeShortcuts(FakeLayouts([global, off, panelOnly]), hotkeys: hotkeys)
        #expect(shortcuts.panelLayout(matching: press)?.id == panelOnly.id)
        #expect(shortcuts.panelLayout(matching: KeyPress(keyCode: 124, modifierFlags: 0x40000)) == nil)
    }
}
