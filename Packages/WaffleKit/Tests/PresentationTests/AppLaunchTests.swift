import Testing
import Presentation

/// 앱이 시작하고 다시 불릴 때 — Dock 아이콘을 누르면 무엇이 뜨는가.
struct AppLaunchTests {
    /// 보이는 창이 없을 때만 설정 창을 연다 — 사람이 직접 여는 창은 그것뿐이다. 창이 있으면 맡겨 둔다.
    @Test
    func theDockIconBringsUpSettingsOnlyWhenNothingShows() {
        #expect(AppLaunch.reopenShowsSettings(hasVisibleWindows: false))
        #expect(!AppLaunch.reopenShowsSettings(hasVisibleWindows: true))
    }
}
