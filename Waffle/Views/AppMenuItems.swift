//
//  AppMenuItems.swift
//  Waffle — Views
//
//  The app menu's own items — seen only with the Dock icon on.
//

import AppKit
import Presentation
import SwiftUI

/// 앱 메뉴의 **(앱 이름)에 관하여**. 탭 선택값을 **먼저** 써야 설정 창이 열려 있든 아니든
/// 정보 탭이 나온다.
struct AboutMenuItem: View {
    let appName: String
    /// The Settings window's pane — the screen's own, kept where the window reads it.
    @AppStorage(PreferenceTab.storageKey) private var settingsPane: String?
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        // 이름을 보간하면 키가 `"About %@"` — 번역은 macOS 가 쓰는 문구 그대로다.
        Button {
            settingsPane = PreferenceTab.about.rawValue
            NSApp.activate(ignoringOtherApps: true)
            openSettings()
        } label: {
            Text("About \(appName)")
        }
    }
}

/// 앱 메뉴의 **설정…** 바로 위 — 메뉴바 메뉴의 같은 자리에 있는 밖에서 온 기능의 항목을 그대로(글 · 켜짐 · 할 일).
/// 그리는 동안 읽으므로, 기능이 관찰되는 값에서 읽으면 그 값이 바뀔 때 다시 그려진다. 그런 기능이 없는 빌드에는 없다.
/// 단축키를 달지 않는다.
struct ExtraMenuButtons: View {
    let feature: (any ExtraFeature)?

    var body: some View {
        if let feature {
            ForEach(Array(feature.menuItems().enumerated()), id: \.offset) { _, item in
                Button(item.title) { item.action() }
                    .disabled(!item.isEnabled)
            }
        }
    }
}

/// 앱 메뉴의 **(앱 이름) 종료**. 시스템 항목과 글자도 동작도 같고 **⌘Q 만 일부러 빠져
/// 있다** — `CommandQShortcut`. 지우면 Dock 아이콘을 켠 상태에서 나갈 길이 없다.
struct QuitMenuItem: View {
    let appName: String

    var body: some View {
        Button {
            NSApp.terminate(nil)
        } label: {
            Text("Quit \(appName)")
        }
    }
}
