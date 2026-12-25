<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — 最简单、最强大的窗口管理器</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/zh-hans/">网站</a> · <a href="https://hobbyworker.me/zh-hans/projects/waffle/">博客</a> · <a href="mailto:support@hobbyworker.me">联系</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <b>简体中文</b> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle 是一款用网格整理窗口的 macOS 菜单栏应用。用快捷键调出网格并选择格子，最前面的窗口就会精确贴合该区域；常用的布局可以保存到一个快捷键上。

![用 Waffle 整理四个窗口——三个用网格面板，第四个拖移到屏幕角落](../.github/waffle-macos.gif)

本仓库的源代码采用 MIT 许可证。发布的应用中有几个部分不在这里：图标、设置窗口中的一页，以及更新功能。

## 功能

- **网格面板**：行数和列数可设为 1 到 12，点击格子即可放置窗口。网格是该屏幕工作区域按比例缩小后的样子，所以你看到的格子就是窗口将要放置的位置
- **布局快捷键**：保存名称、网格区域和按键组合后，无需打开面板，窗口就会移到那个位置
- **屏幕循环**：再次按下同一个布局快捷键，窗口就会移到下一台显示器上的相同位置
- **角落**：把窗口拖移到屏幕角落并稍作停留，事先设定好的位置就会展开；在其中一个位置上松开，窗口就会贴合该区域
- **间距**：屏幕边缘间距和窗口间距可以分别开关
- **让面板保持打开**直到你关闭它，就能一个接一个地整理窗口，面板会跟随最前面的窗口
- **不透明度**：网格和网格之外的区域可分别设置
- **导出、导入和重置设置**（包括布局列表和快捷键）
- 菜单栏应用、登录时自动启动、可选的 Dock 图标、浅色与深色外观、22 种语言

## macOS 与 Windows

Waffle 可在 macOS 和 Windows 上运行。同样的功能，针对各自的操作系统分别打造。

| 仓库 | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## 下载

从 [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) 下载 DMG 并打开，把 **Waffle.app** 拖进“应用程序”文件夹。首次打开时，App 会引导你开启“无障碍”权限（自 macOS 27 起改称“设备控制和数据访问”，自 27.3 起改称“系统与App保护覆盖”）。App 会自行更新。

## 系统要求

- macOS 14.0 (Sonoma) 或更高版本，Apple Silicon 和 Intel
- 需要**无障碍**权限。自 macOS 27 起，这项权限改称**设备控制和数据访问**，自 27.3 起改称**系统与App保护覆盖**。macOS 只允许拥有这项权限的应用移动其他应用的窗口和调整窗口大小。本应用只读取和更改窗口的位置与大小

## 构建

```sh
make build     # 通过 Xcode 构建（警告视为错误）
make test      # 各层的测试 — Domain、DataLayer、Presentation。不启动应用
make app-test  # 需要应用的测试 — 应用会短暂启动
make check     # 编译器无法检查的部分 — 层的边界、项目文件、字符串目录（在 build 之后运行）
```

签名和应用标识设置不在仓库中。首次构建前，请复制示例文件，并填入你自己的 Apple Developer 团队 ID 和 Bundle ID。没有这个文件时，构建会在 `Unable to open base configuration reference file ... Signing.xcconfig` 处停止。

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

网站地址和版权信息可以不填。留空时，应用中不会有网站链接和版权信息。没有图标素材时，应用使用系统的通用图标，菜单栏则使用系统符号。

如果更改了应用名称（`BRAND_NAME`），Xcode 打开项目时会把共享 scheme（`Waffle.xcodeproj/xcshareddata/xcschemes/`）中的应用名称也改成新名称。这是预期中的行为，无需提交。

## 结构

```
Waffle/                    应用 target
├── App/                   入口和组合根。没有任何东西依赖它
├── Views/                 SwiftUI、AppKit 界面。只知道 Presentation
└── Resources/             字符串目录、开源许可证原文
WaffleTests/               需要应用的测试
Packages/WaffleKit/        每层一个模块（Swift 包）
├── Sources/Domain/        规则和用例 — 网格计算、窗口放置、设置、布局列表 — 以及端口。
│                          只用 Foundation（以及 CoreGraphics 的坐标值）
├── Sources/DataLayer/     端口的实现 — 无障碍（AX）、屏幕、快捷键、设置及其存储格式、登录项
├── Sources/Presentation/  视图模型和界面绘制的值。只调用用例，不知道 UI 框架
└── Tests/                 各层的测试 — 无需应用即可运行
```

依赖只从外向内——DataLayer → Domain ← Presentation。各层是独立的模块，反向的 import 无法通过编译；编译器看不到的界线（界面只用 Presentation、Domain 只用 Foundation 等）由 `make check` 检查。负责检查的是 `scripts/check_layers.py`（规则在 `scripts/architecture-rules.json`，本应用各层的位置在 `architecture.json`），偏离规则之处连同原因逐条记录在 `scripts/architecture-exceptions.json` 中。哪个端口由哪个实现提供，只有 `App/CompositionRoot.swift` 这一处知道。无障碍 API 的调用不会离开 `DataLayer`。

标准是在 Swift 6 严格并发检查下零警告。不会靠关闭警告的设置来绕过。

## 使用的库

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — 全局快捷键
