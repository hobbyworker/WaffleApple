import Domain
import PortFakes
import Testing
import Presentation

/// 메뉴바 항목이 보이는 것 — 그림, Dock 배지, 메뉴의 권한 항목.
@MainActor
struct MenuBarModelTests {
    private let permission = FakePermission()

    private func makeModel() -> (MenuBarModel, AccessibilityMonitor) {
        let accessibility = AccessibilityMonitor(access: AccessibilityAccess(permission: permission),
                                                 ticks: { _, _ in {} })
        return (MenuBarModel(accessibility: accessibility), accessibility)
    }

    /// 권한이 없으면 그것이 먼저다 — 권한이 없으면 앱이 아무것도 못 한다. Dock 배지는 권한과 상관없이 표시를 따른다.
    @Test
    func aMissingPermissionComesBeforeTheMark() {
        let (model, accessibility) = makeModel()
        #expect(model.icon(marked: true) == .permissionMissing)
        #expect(model.showsPermissionItem)
        #expect(model.showsDockBadge(marked: true))

        permission.trusted = true
        accessibility.refresh()
        #expect(model.icon(marked: true) == .marked)
        #expect(!model.showsPermissionItem)
    }

    @Test
    func nothingIsMarkedAndTheRightsAreThere() {
        permission.trusted = true
        let (model, _) = makeModel()
        #expect(model.icon(marked: false) == .normal)
        #expect(!model.showsDockBadge(marked: false))
        #expect(!model.showsPermissionItem)
    }
}
