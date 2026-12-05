import Domain
import Foundation
import PortFakes
import Testing

/// 어느 앱에서나 듣는 단축키 — 패널의 것, 그리고 켜져 있는 전역 배치마다 하나. 배치가 바뀌면 따라간다.
@MainActor
struct GlobalHotkeysTests {
    private let hotkeys = FakeHotkeys()

    private func makeLayout(isEnabled: Bool = true, isGlobal: Bool = true) -> LayoutShortcut {
        LayoutShortcut(id: UUID(), name: "배치", grid: GridSize(columns: 2, rows: 1),
                       area: GridArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1),
                       isEnabled: isEnabled, isGlobal: isGlobal)
    }

    @Test
    func thePanelsShortcutAndEveryEnabledGlobalLayoutsWorkAnywhere() {
        let global = makeLayout(), off = makeLayout(isEnabled: false), panelOnly = makeLayout(isGlobal: false)
        let shortcuts = LayoutShortcuts(repository: FakeLayouts([global, off, panelOnly]), hotkeys: hotkeys,
                                        settings: GridSettings(store: FakeSettings()), newID: UUID.init)
        var panelToggles = 0
        var ran: [UUID] = []
        // Held, as the app holds it: a hotkey that goes down finds its layout through it.
        let globalHotkeys = GlobalHotkeys(hotkeys: hotkeys, layouts: shortcuts)
        globalHotkeys.install(gridPanel: { panelToggles += 1 }, layout: { ran.append($0.id) })

        #expect(Set(hotkeys.watched.keys) == [.gridPanel, .layout(global.id)])
        hotkeys.press(.gridPanel)
        hotkeys.press(.layout(global.id))
        #expect(panelToggles == 1)
        #expect(ran == [global.id])
    }

    /// 배치를 끄거나 패널 전용으로 바꾸면 그 단축키는 풀리고, 다시 켜면 걸린다. 지우면 풀린다.
    @Test
    func theRegisteredHotkeysFollowTheLayouts() {
        let layout = makeLayout()
        let hotkeys = hotkeys
        let shortcuts = LayoutShortcuts(repository: FakeLayouts([layout]), hotkeys: hotkeys,
                                        settings: GridSettings(store: FakeSettings()), newID: UUID.init)
        let global = GlobalHotkeys(hotkeys: hotkeys, layouts: shortcuts)
        global.install(gridPanel: {}, layout: { _ in })

        shortcuts.setEnabled(false, id: layout.id)
        #expect(hotkeys.watched[.layout(layout.id)] == nil)
        shortcuts.setEnabled(true, id: layout.id)
        #expect(hotkeys.watched[.layout(layout.id)] != nil)

        var panelOnly = layout
        panelOnly.isGlobal = false
        shortcuts.save(panelOnly)
        #expect(hotkeys.watched[.layout(layout.id)] == nil)

        let added = makeLayout()
        shortcuts.save(added)
        #expect(hotkeys.watched[.layout(added.id)] != nil)
        shortcuts.delete(id: added.id)
        #expect(hotkeys.watched[.layout(added.id)] == nil)
    }

    /// 한 조합은 한 가지만 한다 — 패널의 것이 먼저, 그다음은 목록에서 위에 있는 켜진 전역 배치. 녹음 칸이 거절하기 전에 겹쳐 둔
    /// 것, 손으로 고친 설정 파일의 것도 그렇다.
    @Test
    func aCombinationKeptTwiceRunsOnlyTheFirst() {
        let first = makeLayout(), second = makeLayout(), third = makeLayout()
        let shared = Hotkey(keyCode: 123, modifiers: 6144), panel = Hotkey(keyCode: 5, modifiers: 6144)
        hotkeys.stored[.layout(first.id)] = shared
        hotkeys.stored[.layout(second.id)] = shared
        hotkeys.stored[.gridPanel] = panel
        hotkeys.stored[.layout(third.id)] = panel
        let shortcuts = LayoutShortcuts(repository: FakeLayouts([first, second, third]), hotkeys: hotkeys,
                                        settings: GridSettings(store: FakeSettings()), newID: UUID.init)
        var panelToggles = 0
        var ran: [UUID] = []
        let globalHotkeys = GlobalHotkeys(hotkeys: hotkeys, layouts: shortcuts)
        globalHotkeys.install(gridPanel: { panelToggles += 1 }, layout: { ran.append($0.id) })

        hotkeys.press(keys: shared)
        #expect(ran == [first.id])
        hotkeys.press(keys: panel)
        #expect(panelToggles == 1)
        #expect(ran == [first.id])
    }

    /// 단축키는 눌린 그때 배치를 찾는다 — 그새 바뀐 배치가 돈다.
    @Test
    func aHotkeyRunsItsLayoutAsItIsWhenPressed() {
        let layout = makeLayout()
        let shortcuts = LayoutShortcuts(repository: FakeLayouts([layout]), hotkeys: hotkeys,
                                        settings: GridSettings(store: FakeSettings()), newID: UUID.init)
        var ran: [LayoutShortcut] = []
        let globalHotkeys = GlobalHotkeys(hotkeys: hotkeys, layouts: shortcuts)
        globalHotkeys.install(gridPanel: {}, layout: { ran.append($0) })
        var renamed = layout
        renamed.name = "새 이름"
        shortcuts.save(renamed)
        hotkeys.press(.layout(layout.id))
        #expect(ran == [renamed])
    }
}
