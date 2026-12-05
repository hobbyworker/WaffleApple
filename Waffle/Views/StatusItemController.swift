//
//  StatusItemController.swift
//  Waffle — Views
//
//  The menu-bar item: a click opens the grid panel, a right-click (or ⌃-click)
//  shows the menu. AppKit rather than SwiftUI's `MenuBarExtra`, which can't tell
//  the two clicks apart. Clicking never activates the app, so the window in front
//  stays the panel's target. The item is always visible and can't be dragged out.
//

import AppKit
import Observation
import Presentation

/// Made by the composition root with the rest; it goes into the menu bar with `install()`, once the app has finished
/// launching.
final class StatusItemController: NSObject {
    private var statusItem: NSStatusItem?
    private let panel: GridPanelController
    private let menuBar: MenuBarModel
    private let extraFeature: (any ExtraFeature)?
    private let accessibility: AccessibilityMonitor
    private let interface: InterfaceSettingsViewModel
    private let settingsWindow: SettingsWindowOpener
    private let appName: String

    init(panel: GridPanelController, menuBar: MenuBarModel, extraFeature: (any ExtraFeature)?,
         accessibility: AccessibilityMonitor, interface: InterfaceSettingsViewModel,
         settingsWindow: SettingsWindowOpener, appName: String) {
        self.panel = panel
        self.menuBar = menuBar
        self.extraFeature = extraFeature
        self.accessibility = accessibility
        self.interface = interface
        self.settingsWindow = settingsWindow
        self.appName = appName
        super.init()
    }

    /// Puts the item in the menu bar — once.
    func install() {
        guard statusItem == nil else { return }
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        self.statusItem = statusItem
        if let button = statusItem.button {
            button.image = icon(.normal, mark: nil)
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            // VoiceOver 의 누르기는 왼쪽 클릭과 같다(패널). 메뉴는 동작 목록에서 연다.
            button.setAccessibilityCustomActions([
                NSAccessibilityCustomAction(name: String(localized: "Show Menu")) { [weak self] in
                    self?.showMenu()
                    return true
                },
            ])
        }
        // 바깥 기능이 표시를 원하는 동안 아이콘에 점을 찍고 Dock 아이콘에 배지를 단다.
        extraFeature?.watchMark { [weak self] in self?.markChanged() }
        watchPermission()
        showDockBadge()
        refreshButton()
    }

    private func markChanged() {
        showDockBadge()
        refreshButton()
    }

    /// What the mark on the icons says — nil while they carry none.
    private var mark: String? {
        extraFeature?.mark(appName: appName)
    }

    /// Shows only for users who turned the Dock icon on; a no-op otherwise.
    private func showDockBadge() {
        NSApp.dockTile.badgeLabel = menuBar.showsDockBadge(marked: mark != nil) ? "1" : nil
    }

    private func refreshButton() {
        guard let button = statusItem?.button else { return }
        let mark = self.mark
        let state = menuBar.icon(marked: mark != nil)
        button.image = icon(state, mark: mark)
        // 전용 그림이 없을 때만 흐리게 — 있으면 그림이 이미 그 뜻을 담고 있고,
        // 여기서 또 흐리게 하면 두 번 흐려진다.
        button.appearsDisabled = state == .permissionMissing && NSImage(named: Self.permissionIconAsset) == nil
        button.toolTip = state == .permissionMissing
            ? String(localized: "\(AccessibilityPermission.name) Permission Required")
            : nil
    }

    /// `isTrusted` 는 알림이 아니라 관찰로 온다. 한 번 불리고 끝이라 그 자리에서 다시 건다.
    ///
    /// ⚠️ `onChange` 는 값이 **바뀌기 직전에** 불린다 (willSet 자리다). 거기서 바로 읽으면
    /// 옛 값이 나와 아이콘이 한 걸음 뒤처진다 — 권한을 껐는데 그대로인 것이 그 모습이다.
    /// 그래서 읽는 일을 다음 차례로 미룬다.
    private func watchPermission() {
        withObservationTracking {
            _ = accessibility.isTrusted
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                self.refreshButton()
                self.watchPermission()
            }
        }
    }

    /// 에셋 카탈로그에 있으면 그 그림을 쓴다. 18×18pt 템플릿, 사방 1pt 여백.
    private static let iconAsset = "MenuBarIcon"
    private static let markedIconAsset = "MenuBarIconMarked"
    /// 격자는 흐리고 우 하단에 경고 마크.
    private static let permissionIconAsset = "MenuBarIconPermission"

    /// 메뉴바 아이콘. 템플릿 이미지라 시스템이 메뉴바 밝기와 강조 상태에 맞춰 칠한다.
    /// 에셋이 없을 때 그리는 점은 둘레를 먼저 파낸다 — 안 그러면 메뉴바 크기에서
    /// 격자와 한 덩어리로 보인다.
    private func icon(_ state: MenuBarIcon, mark: String?) -> NSImage? {
        let badged = state == .marked
        let name: String
        switch state {
        case .normal: name = appName
        case .marked: name = mark ?? appName
        case .permissionMissing: name = String(localized: "\(appName) — permission required")
        }
        let asset: String
        switch state {
        case .normal: asset = Self.iconAsset
        case .marked: asset = Self.markedIconAsset
        case .permissionMissing: asset = Self.permissionIconAsset
        }
        if let image = NSImage(named: asset) ?? (state == .permissionMissing ? NSImage(named: Self.iconAsset) : nil) {
            image.isTemplate = true
            image.accessibilityDescription = name
            return image
        }
        guard let symbol = NSImage(systemSymbolName: "rectangle.split.3x3",
                                   accessibilityDescription: name)
        else { return nil }
        symbol.isTemplate = true
        guard badged else { return symbol }

        // 포인트가 아니라 기호 크기의 비율 — 시스템이 어떤 크기를 주든 같은 점이 된다.
        let image = NSImage(size: symbol.size, flipped: false) { rect in
            symbol.draw(in: rect)
            let diameter = rect.height * 0.25
            let margin = rect.height * 0.07
            let dot = CGRect(x: rect.maxX - diameter - margin, y: rect.maxY - diameter - margin,
                             width: diameter, height: diameter)
            NSColor.black.setFill()
            NSGraphicsContext.current?.compositingOperation = .destinationOut
            NSBezierPath(ovalIn: dot.insetBy(dx: -rect.height * 0.045, dy: -rect.height * 0.045)).fill()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            NSBezierPath(ovalIn: dot).fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = name
        return image
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            panel.toggle()
        }
    }

    /// 메뉴는 이 클릭 동안만 항목에 붙인다. 붙어 있는 동안에는 왼쪽 클릭도 메뉴가 된다.
    private func showMenu() {
        statusItem?.menu = makeMenu()
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.appearance = interface.appearance.nsAppearance

        // ⚠️ 항목에 단축키를 달지 않는다. 상태바 메뉴의 단축키는 메뉴가 열려 있을 때만
        // 먹어서 쓸모가 없고, 표시하면 그 조합이 이 항목의 것이라고 거짓으로 광고하게 된다.
        menu.addItem(menuItem(String(localized: "Open \(appName)"), #selector(openPanel)))
        menu.addItem(.separator())
        // 권한이 없으면 그 사실과 고치는 길을 메뉴 맨 위 가까이 둔다 — 흐린 아이콘만으로는
        // 무엇이 문제인지 알 수 없다.
        if menuBar.showsPermissionItem {
            menu.addItem(permissionItem())
            menu.addItem(.separator())
        }
        // 바깥 기능의 항목은 설정과 한 묶음으로, 설정 바로 위에 둔다. 그런 기능이 없는 빌드에는 없다.
        for extra in extraFeature?.menuItems() ?? [] {
            menu.addItem(extraMenuItem(extra))
        }
        menu.addItem(settingsItem())
        menu.addItem(.separator())
        // 앱에서 나가는 유일한 길 (⌘Q 는 창을 닫는다).
        menu.addItem(menuItem(String(localized: "Quit"), #selector(quit)))
        return menu
    }

    /// 설정 항목은 톱니바퀴를 단다 — macOS 가 표준 설정 항목에 다는 그림(`gear`)이다.
    ///
    /// macOS 27 은 메뉴 항목의 그림을 기본으로 숨기고(`preferredImageVisibility` 가
    /// `.automatic`) 표준 설정 항목의 것만 보여 준다. 무엇이 표준인지는 동작의 선택자
    /// 이름(`openSettings`)으로 가리는데, 그 우연에 기대지 않고 그림과 보이기를 직접 정한다.
    /// When the deployment floor reaches macOS 27, delete the availability check.
    private func settingsItem() -> NSMenuItem {
        let item = menuItem(String(localized: "Settings…"), #selector(openSettings))
        item.image = NSImage(systemSymbolName: "gear", accessibilityDescription: nil)
        if #available(macOS 27, *) {
            item.preferredImageVisibility = .visible
        }
        return item
    }

    /// 설정 ▸ 권한과 같은 주황 경고다 — 같은 사실을 두 곳에서 같은 색으로 말한다.
    ///
    /// 기호는 그림이 아니라 **글자**다. `NSMenuItem.image` 로 넣은 SF Symbol 은 색을
    /// 팔레트로 주든 픽셀로 구워 넣든 화면에 안 나왔다 — macOS 27 은 메뉴 항목의 그림을
    /// 기본으로 숨기기 때문이다(`settingsItem()`). 글자는 그 규칙과 상관없이 늘 보이고,
    /// `U+26A0 + U+FE0E` 는 글자 표기라 이모지가 아니라 **제목의 색을 그대로 받는다.**
    private static let warningMark = "\u{26A0}\u{FE0E}\u{00A0}"

    private func permissionItem() -> NSMenuItem {
        let title = String(localized: "\(AccessibilityPermission.name) Permission Required…")
        let item = menuItem(title, #selector(openPermission))
        item.attributedTitle = NSAttributedString(
            string: Self.warningMark + title,
            attributes: [.foregroundColor: NSColor.systemOrange])
        return item
    }

    private func menuItem(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    /// 바깥 기능의 항목 — 글자와 켜짐은 그 기능이 정하고, 누르면 그 기능의 동작을 부른다.
    private func extraMenuItem(_ extra: ExtraMenuItem) -> NSMenuItem {
        let item = menuItem(extra.title, #selector(chooseExtra(_:)))
        item.isEnabled = extra.isEnabled
        item.representedObject = ExtraAction(extra.action)
        return item
    }

    /// 여는 항목이지 닫는 항목이 아니다 — 이미 열려 있으면 그대로 두는 것은 `open()` 이 정한다.
    @objc private func openPanel() {
        panel.open()
    }

    @objc private func openPermission() {
        accessibility.presentPermissionWindow()
    }

    @objc private func chooseExtra(_ sender: NSMenuItem) {
        (sender.representedObject as? ExtraAction)?.run()
    }

    @objc private func openSettings() {
        settingsWindow.show()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

/// A feature's menu action, carried on its item.
private final class ExtraAction {
    let run: @MainActor () -> Void

    init(_ run: @escaping @MainActor () -> Void) {
        self.run = run
    }
}
