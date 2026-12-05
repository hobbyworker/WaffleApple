import Presentation
import Testing

/// 설정 창이 여는 칸 — 간직한 칸이 아직 있으면 그 칸, 없거나 사라진 칸이면 첫 칸(일반).
struct SettingsPanesTests {
    @Test
    func aKeptPaneThatIsGoneOpensTheFirst() {
        let panes = ["general", "grid", "about", "support"]
        #expect(SettingsPanes.shown(kept: "grid", among: panes) == "grid")
        #expect(SettingsPanes.shown(kept: "support", among: panes) == "support")
        #expect(SettingsPanes.shown(kept: "removed", among: panes) == "general")
        #expect(SettingsPanes.shown(kept: nil, among: panes) == "general")
        #expect(SettingsPanes.shown(kept: "grid", among: []) == nil)
    }
}
