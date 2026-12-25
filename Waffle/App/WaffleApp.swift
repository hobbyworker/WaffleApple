//
//  WaffleApp.swift
//  Waffle — App
//
//  Menu-bar (accessory) app: no main window. The status item, the grid panel and
//  global hotkeys drive everything; `CompositionRoot` wires what stands behind them.
//

import SwiftUI
import AppKit
import Presentation

/// Lifecycle phases SwiftUI doesn't surface. The stored Dock-icon choice is applied
/// in `applicationWillFinishLaunching`, the earliest point `NSApp` exists — later
/// and `LSUIElement = YES` has already won.
///
/// SwiftUI makes the delegate itself, with `init()`, so what it runs on arrives as a
/// property: `WaffleApp.init` sets ``services`` before any of these callbacks.
final class AppDelegate: NSObject, NSApplicationDelegate {
    var services: AppServices?

    func applicationWillFinishLaunching(_ notification: Notification) {
        services?.launch.willFinishLaunching()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        CommandQShortcut.install()
        services?.statusItem.install()
        services?.launch.didFinishLaunching()
    }

    /// Dock 아이콘을 눌렀을 때 — 설정 창을 열지는 `AppLaunch` 가 정한다. 열면 `false` 를 돌려
    /// SwiftUI 의 기본 동작(첫 창 되살리기)을 막는다.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        guard AppLaunch.reopenShowsSettings(hasVisibleWindows: hasVisibleWindows) else { return true }
        services?.settingsWindow.show()
        return false
    }
}

@main
struct WaffleApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var services: AppServices

    private var scheme: ColorScheme? {
        services.interface.appearance.colorScheme
    }

    init() {
        let services = CompositionRoot.makeServices()
        // First, before anything is laid out: AppKit settles the layout direction the first time it
        // is asked, and building the services lays nothing out.
        services.launch.prepare()
        _services = State(initialValue: services)
        // The delegate is SwiftUI's — made with `init()` — so it is handed what it runs on by
        // property, before its first callback.
        appDelegate.services = services
    }

    var body: some Scene {
        Settings {
            PreferenceView(extraFeature: services.extraFeature, layouts: services.layouts,
                           accessibility: services.accessibility, settings: services.settings,
                           interface: services.interface, grid: services.grid, corner: services.corner,
                           developerLog: services.developerLog, logWindow: services.logWindow,
                           appInfo: services.appInfo, extraPanes: services.extraPanes,
                           paneRequest: services.settingsWindow.paneRequest)
                .preferredColorScheme(scheme)
                .background(SettingsWindowReader(opener: services.settingsWindow, appName: services.appInfo.name))
        }
        .commands {
            // 앱 메뉴의 **(앱 이름)에 관하여**를 설정 ▸ 정보로 보낸다. macOS 기본 항목은
            // 아이콘과 버전만 있는 작은 창인데, 같은 내용이 정보 탭에 이미 있다.
            CommandGroup(replacing: .appInfo) {
                AboutMenuItem(appName: services.appInfo.name)
            }

            // 밖에서 온 기능의 항목은 메뉴바 메뉴와 같은 자리 — **설정…** 바로 위, 구분선 없이 한 묶음.
            CommandGroup(before: .appSettings) {
                ExtraMenuButtons(feature: services.extraFeature)
            }

            // 표준 종료 항목을 글자·동작은 같고 **⌘Q 만 뺀** 것으로 갈아 끼운다. 런타임에
            // 단축키를 떼면 SwiftUI 가 씬이 바뀔 때 앱 메뉴를 다시 세우므로 뒤쫓기가 된다.
            // 액세서리 상태에서도 필요하다 — `sendEvent` 는 안 보이는 메뉴에도 ⌘ 를 묻는다.
            CommandGroup(replacing: .appTermination) {
                QuitMenuItem(appName: services.appInfo.name)
            }
        }
        // 화면이 스스로 간직하는 값(`@AppStorage` — 설정 창의 탭 · 로그 창의 맨 위 표시)도 앱이 설정을 두는 도메인에 —
        // 시험이 띄운 실행이면 시험의 도메인이다. 씬에 걸어 내용과 명령이 같은 곳을 쓴다.
        .defaultAppStorage(services.appStorage)

        // 메뉴바 상태 항목은 씬이 아니라 AppKit 이다 — 왼쪽 클릭(격자 패널)과 오른쪽
        // 클릭(메뉴)이 달라 `MenuBarExtra` 로는 안 된다. `StatusItemController` 참조.
    }
}
