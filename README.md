<p align="center"><img src=".github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — the easiest, most powerful window manager</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/">Website</a> · <a href="https://hobbyworker.me/en/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contact</a></p>

<p align="center"><b>English</b> · <a href="docs/README.ko.md">한국어</a> · <a href="docs/README.ar.md">العربية</a> · <a href="docs/README.de.md">Deutsch</a> · <a href="docs/README.es.md">Español</a> · <a href="docs/README.es-419.md">Español (Latinoamérica)</a> · <a href="docs/README.fr.md">Français</a> · <a href="docs/README.hi.md">हिन्दी</a> · <a href="docs/README.id.md">Bahasa Indonesia</a> · <a href="docs/README.it.md">Italiano</a> · <a href="docs/README.ja.md">日本語</a> · <a href="docs/README.nl.md">Nederlands</a> · <a href="docs/README.pl.md">Polski</a> · <a href="docs/README.pt-BR.md">Português (Brasil)</a> · <a href="docs/README.pt-PT.md">Português (Portugal)</a> · <a href="docs/README.ru.md">Русский</a> · <a href="docs/README.sv.md">Svenska</a> · <a href="docs/README.th.md">ไทย</a> · <a href="docs/README.tr.md">Türkçe</a> · <a href="docs/README.vi.md">Tiếng Việt</a> · <a href="docs/README.zh-Hans.md">简体中文</a> · <a href="docs/README.zh-Hant.md">繁體中文</a></p>

Waffle is a macOS menu-bar app that arranges windows on a grid. Press a shortcut,
the grid appears over your screen, and the cell you pick is where the front window
lands. Layouts you use often go behind a shortcut of their own.

![Waffle arranging four windows — three with the grid panel, the fourth by dragging it to a corner of the screen](.github/waffle-macos.gif)

The source in this repository is MIT licensed. A few parts of the shipped app are
not in it — its icons, one pane of the Settings window and its updates.

## Features

- **Grid panel** — 1 to 12 columns and rows; click a cell to place the window.
  The grid is that screen's work area drawn to scale, so the cells you see are
  the spots a window will land on
- **Layout shortcuts** — save a name, a grid area and a key combination, and the
  window goes there without the panel appearing
- **Screen cycling** — press the same layout shortcut again and the window moves
  to the same spot on the next display
- **Corners** — drag a window to a corner of the screen and pause there, and the
  places you set for that corner fan out; drop the window on one and it fits that area
- **Margins** — screen edges and the gaps between windows, switched on separately
- **Keep the panel open** and fit one window after another; the panel follows the
  front window
- **Opacity** — the grid and everything around it, set apart
- **Export, import and reset settings**, layouts and their shortcuts included
- Menu-bar app, launch at login, optional Dock icon, light and dark, 22 languages

## macOS and Windows

Waffle runs on macOS and Windows. Each edition is built separately for its own system, with the same features.

| Repository | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Download

Download the DMG from [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), open it and drag **Waffle.app** to Applications. On first launch it walks you through turning on the Accessibility permission (Device Control and Data Access from macOS 27 on, System & App Protection Override from 27.3 on). The app keeps itself up to date.

## Requirements

- macOS 14.0 (Sonoma) or later, Apple Silicon and Intel
- The **Accessibility** permission — called **Device Control and Data Access**
  from macOS 27 on and **System & App Protection Override** from 27.3 on. macOS
  allows moving and resizing other apps' windows only for apps that have it. The
  app reads and changes where windows are and how big they are, nothing else

## Building

```sh
make build     # builds through Xcode (warnings are errors)
make test      # the layers' tests — Domain, DataLayer, Presentation. The app isn't launched
make app-test  # the tests that need the app — it launches briefly
make check     # what the compiler can't hold — layers, project file, catalogs (after build)
```

Signing and identity settings are not in the repository. Before your first build,
copy the example and fill in your Apple Developer team ID and a bundle ID of your
own. Without that file the build stops at
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

The site address and copyright line are optional. Left empty, the build has no
links to a site and no copyright line. Without icon artwork the app gets the
system's generic icon, and the menu bar a system symbol.

If you give the app another name (`BRAND_NAME`), Xcode rewrites the product name
inside the shared scheme (`Waffle.xcodeproj/xcshareddata/xcschemes/`) to it when it
opens the project. That is expected; there is no need to commit it.

## Structure

```
Waffle/                    the app target
├── App/                   entry point and composition root. Nothing depends on it
├── Views/                 SwiftUI and AppKit screens. They know Presentation only
└── Resources/             string catalog, open-source license texts
WaffleTests/               tests that need the app itself
Packages/WaffleKit/        one module per layer (a Swift package)
├── Sources/Domain/        the rules and use cases — grid maths, placements, settings, the layout list —
│                          and the ports. Foundation only (and CoreGraphics' coordinates)
├── Sources/DataLayer/     the ports' implementations — Accessibility (AX), screens, shortcuts, settings and
│                          how they are stored, login item
├── Sources/Presentation/  view models and the values the screens draw. Use cases only, no UI framework
└── Tests/                 each layer's tests, run without the app
```

Dependencies point inward only — DataLayer → Domain ← Presentation. The layers are
modules, so an import that points the wrong way doesn't compile; the lines the
compiler can't see (the screens use Presentation alone, Domain uses Foundation alone,
and so on) `make check` holds — through `scripts/check_layers.py`, with the rules in
`scripts/architecture-rules.json` and this app's layers in `architecture.json`. Each place the app departs from
the rules is listed with its reason in `scripts/architecture-exceptions.json`. `App/CompositionRoot.swift` is the one place that knows
which implementation stands behind which port. Accessibility API calls never leave
`DataLayer`.

Zero warnings under Swift 6 strict concurrency is the bar. Warnings are fixed,
not switched off.

## Built with

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — global shortcuts
