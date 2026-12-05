import Domain
import Foundation
import PortFakes
import Testing
import Presentation

/// 설정 화면들의 뷰모델 — 둔 값 그대로 보이고, 바꾸면 곧바로 남기며, 다른 곳(패널의 접힌 조절기 같은)에서
/// 바뀌면 그 자리에서 따라온다. 읽어 들이는 동안에는 아무것도 되쓰지 않는다.
@MainActor
struct SettingsViewModelTests {
    private let store = FakeSettings()

    // MARK: - 격자 · 여백

    /// 저장된 값이 범위 밖이면(손으로 고친 파일) 설정 창은 배치가 실제로 쓰는 값 — 범위 안의 값 — 을 보인다.
    @Test
    func theGridPanesShowWhatIsSetWithinItsRange() {
        store.set(150, for: .marginLeft)    // 슬라이더 너머, 손으로 친 값
        store.set(300, for: .marginTop)     // 범위 밖
        store.set(0.1, for: .gridOpacity)   // 범위 밖
        store.set(40, for: .columns)        // 범위 밖
        let model = GridSettingsViewModel(settings: GridSettings(store: store))
        #expect(model.marginLeft == 150)
        #expect(model.marginTop == 200)
        #expect(model.gridOpacity == 0.3)
        #expect(model.columns == 12)
        #expect(store.ints[.marginTop] == 300)   // 읽기만 했다 — 되쓰지 않는다
    }

    @Test
    func aChangeOnTheScreenIsKeptAtOnce() {
        let model = GridSettingsViewModel(settings: GridSettings(store: store))
        model.columns = 9
        model.keepsPanelOpen = false
        model.gapVertical = 30
        model.cyclesScreens = true
        #expect(store.ints[.columns] == 9)
        #expect(store.bools[.keepsPanelOpen] == false)
        #expect(store.ints[.gapVertical] == 30)
        #expect(store.bools[.cyclesScreens] == true)
    }

    /// 패널의 접힌 조절기가 바꾼 값도 설정 창이 곧바로 보인다. 그때 아무것도 되쓰지 않는다.
    @Test
    func aChangeElsewhereShowsAtOnceAndIsNotWrittenBack() {
        let model = GridSettingsViewModel(settings: GridSettings(store: store))
        let settings = GridSettings(store: store)
        settings.showsResizePreview = false
        #expect(!model.showsResizePreview)
        let writes = store.writes
        store.ints[.rows] = 3
        store.changedElsewhere()
        #expect(model.rows == 3)
        #expect(store.writes == writes)
    }

    /// 칸에 200 이 넘는 여백을 적어도 설정은 200 으로 두고, 화면은 둔 값을 보인다.
    @Test
    func aMarginPastTwoHundredShowsAsKept() {
        let model = GridSettingsViewModel(settings: GridSettings(store: store))
        model.marginTop = 350
        #expect(store.ints[.marginTop] == 200)
        #expect(model.marginTop == 200)
        model.marginTop = 350
        #expect(model.marginTop == 200)
        model.gapVertical = -4
        #expect(store.ints[.gapVertical] == 0 && model.gapVertical == 0)
    }

    // MARK: - 모서리

    @Test
    func theCornerPaneEditsASpotsPlacesAndKeepsThem() throws {
        let places = FakeCornerPlaces()
        let model = CornerPaletteSettingsViewModel(settings: CornerPaletteSettings(store: store, places: places, newID: UUID.init))
        let spot = PaletteSpot.topLeft
        #expect(model.places(at: spot).count == 4)   // 처음 목록
        #expect(model.opens(at: spot))

        let editor = model.newPlaceEditor(at: spot)
        #expect(editor.grid == model.places(at: spot).last?.grid)
        editor.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        let new = try #require(editor.save())
        #expect(model.places(at: spot).last == new)
        #expect(places.kept[.topLeft]?.last?.id == new.id)

        let ids = model.places(at: spot).map(\.id)
        #expect(model.move(ids[4], to: ids[0], at: spot))             // 맨 앞으로
        #expect(model.places(at: spot).map(\.id) == [ids[4], ids[0], ids[1], ids[2], ids[3]])
        #expect(model.move(ids[4], to: nil, at: spot))                // 더하기 칸 위: 맨 뒤로
        #expect(model.places(at: spot).map(\.id) == ids)
        #expect(!model.move(ids[4], to: nil, at: spot))               // 이미 거기
        #expect(!model.move(ids[1], to: ids[1], at: spot))            // 제자리

        model.delete(ids[0], at: spot)
        #expect(model.places(at: spot).map(\.id) == Array(ids.dropFirst()))
        #expect(places.kept[.topLeft]?.map(\.id) == Array(ids.dropFirst()))

        model.restoreDefaults(at: spot)
        #expect(places.kept[.topLeft] == nil)
        #expect(model.places(at: spot).count == 4)
    }

    @Test
    func aSpotIsFullAtFifteen() {
        let places = FakeCornerPlaces()
        let model = CornerPaletteSettingsViewModel(settings: CornerPaletteSettings(store: store, places: places, newID: UUID.init))
        while model.canAddPlace(at: .right) {
            let editor = model.newPlaceEditor(at: .right)
            editor.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
            editor.save()
        }
        #expect(model.places(at: .right).count == CornerPaletteSettingsViewModel.maxPlaces)
        #expect(CornerPaletteSettingsViewModel.maxPlaces == 15)
        // 가득 찬 뒤의 새 자리는 붙지 않는다.
        let more = model.newPlaceEditor(at: .right)
        more.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        more.save()
        #expect(model.places(at: .right).count == 15)
    }

    /// 처음 목록의 자리를 열어 둔 사이 다른 설정이 쓰여도(패널의 격자 같은), 저장은 그 자리를 바꾼다 — 새 자리로 붙지 않는다.
    @Test
    func aDefaultPlaceEditedAfterAnotherSettingChangedIsChangedWhereItIs() throws {
        let places = FakeCornerPlaces()
        let model = CornerPaletteSettingsViewModel(settings: CornerPaletteSettings(store: store, places: places, newID: UUID.init))
        let spot = PaletteSpot.topLeft
        let before = model.places(at: spot)
        let editor = try #require(model.placeEditor(for: before[0].id, at: spot))
        store.set(3, for: .columns)
        store.changedElsewhere()
        #expect(model.places(at: spot) == before)
        editor.setColumns(4)
        editor.setRows(4)
        editor.area = CellArea(column: 0, row: 0, columnSpan: 2, rowSpan: 2)
        editor.save()
        let after = model.places(at: spot)
        #expect(after.count == before.count)
        #expect(after.map(\.id) == before.map(\.id))
        #expect(after[0].grid == GridDimensions(columns: 4, rows: 4))
        #expect(Array(after.dropFirst()) == Array(before.dropFirst()))
    }

    /// 자리 편집기 — 새 자리는 영역이 비어 있어 저장할 수 없고, 격자를 바꾸면 고른 영역이 빈다. 있던 자리는 제 영역으로 연다.
    @Test
    func thePlaceEditorWaitsForAnAreaAndANewGridClearsIt() throws {
        let model = CornerPaletteSettingsViewModel(settings: CornerPaletteSettings(store: store, places: FakeCornerPlaces(), newID: UUID.init))
        let new = model.newPlaceEditor(at: .left)
        #expect(new.isNew && new.area == nil && !new.canSave && new.save() == nil)
        #expect(model.places(at: .left).count == 2)
        new.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        #expect(new.canSave)
        new.setColumns(new.grid.columns)
        #expect(new.area != nil)
        new.setColumns(new.grid.columns + 1)
        #expect(new.area == nil)
        new.area = CellArea(column: 0, row: 0, columnSpan: 1, rowSpan: 1)
        new.setRows(new.grid.rows + 1)
        #expect(new.area == nil)

        let kept = model.places(at: .left)[1]
        let editor = try #require(model.placeEditor(for: kept.id, at: .left))
        #expect(!editor.isNew && editor.area == kept.area && editor.grid == kept.grid && editor.canSave)
        #expect(model.placeEditor(for: UUID(), at: .left) == nil)
    }

    @Test
    func theCornerSwitchIsKeptAndFollowed() {
        let model = CornerPaletteSettingsViewModel(settings: CornerPaletteSettings(store: store, places: FakeCornerPlaces(), newID: UUID.init))
        #expect(model.isEnabled)
        model.isEnabled = false
        #expect(store.bools[.cornerPaletteEnabled] == false)
        store.bools[.cornerPaletteEnabled] = true
        store.changedElsewhere()
        #expect(model.isEnabled)
    }

    // MARK: - UI

    @Test
    func theLanguagePickerChoosesNowAndAppliesForTheNextLaunch() {
        let system = FakeSystem()
        let model = InterfaceSettingsViewModel(settings: InterfaceSettings(store: store, system: system))
        #expect(model.languageChoice == UILanguage.system)
        #expect(model.chooseLanguage("ko"))
        #expect(model.languageChoice == "ko")
        #expect(store.languageValue == .language("ko"))
        #expect(system.preferredLanguages == .some(["ko"]))
        // 같은 것을 다시 고르면 아무것도 하지 않고, 다시 실행을 묻지도 않는다.
        #expect(!model.chooseLanguage("ko"))
        #expect(model.chooseLanguage(UILanguage.system))
        #expect(store.languageValue == .followSystem)
        #expect(system.preferredLanguages == .some(nil))
    }

    @Test
    func appearanceAndDockAreKeptAndFollowed() {
        let system = FakeSystem()
        let model = InterfaceSettingsViewModel(settings: InterfaceSettings(store: store, system: system))
        model.appearance = .dark
        #expect(store.appearanceValue == .dark)
        model.showsDockIcon = true
        #expect(store.bools[.showsDockIcon] == true && system.dockIcon == true)
        model.showsDockIcon = false
        #expect(store.bools[.showsDockIcon] == false && system.dockIcon == false)

        // 다른 곳에서 바뀐 것은 따라 읽기만 한다 — Dock 은 실행할 때 적용한다.
        store.bools[.showsDockIcon] = true
        store.changedElsewhere()
        #expect(model.showsDockIcon && system.dockIcon == false)

        store.appearanceValue = .light
        store.changedElsewhere()
        #expect(model.appearance == .light)
    }
}
