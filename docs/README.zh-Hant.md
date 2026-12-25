<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — 最簡單、最強大的視窗管理器</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/zh-hant/">網站</a> · <a href="https://hobbyworker.me/zh-hant/projects/waffle/">部落格</a> · <a href="mailto:support@hobbyworker.me">聯絡</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <b>繁體中文</b></p>

Waffle 是一款用網格整理視窗的 macOS 選單列 App。用快速鍵叫出網格並選擇格子，最前方的視窗就會精準地放進那個範圍；常用的佈局可以儲存到一個快速鍵上。

![用 Waffle 整理四個視窗——三個用網格面板，第四個拖移到螢幕角落](../.github/waffle-macos.gif)

本儲存庫的原始碼採用 MIT 授權。發佈的 App 有幾個部分不在這裡：圖像、設定視窗中的一頁，以及更新功能。

## 功能

- **網格面板**：欄數和列數可設為 1 到 12，按一下格子即可放置視窗。網格是該螢幕工作區域按比例縮小後的樣子，所以你看到的格子就是視窗會放置的位置
- **佈局快速鍵**：儲存名稱、網格範圍和按鍵組合後，不必打開面板，視窗就會移到那個位置
- **螢幕循環**：再按一次同一個佈局快速鍵，視窗就會移到下一台顯示器上的相同位置
- **角落**：把視窗拖移到螢幕角落並稍作停留，事先設定好的位置就會展開；在其中一個位置上放開，視窗就會貼齊該範圍
- **間距**：螢幕邊緣間距和視窗間距可以分別開關
- **讓面板保持開啟**直到你關閉它，就能一個接一個地整理視窗，面板會跟著最前方的視窗
- **不透明度**：網格和網格以外的區域可分別設定
- **輸出、輸入和重置設定**（包括佈局列表和快速鍵）
- 選單列 App、登入時自動啟動、可選的 Dock 圖像、淺色與深色外觀、22 種語言

## macOS 與 Windows

Waffle 可在 macOS 和 Windows 上執行。同樣的功能，針對各自的作業系統分別打造。

| 儲存庫 | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## 下載

從 [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) 下載 DMG 並打開，把 **Waffle.app** 拖進「應用程式」檔案夾。第一次打開時，App 會引導你開啟「輔助使用」權限（自 macOS 27 起改稱「裝置控制和資料取用」，自 27.3 起改稱「覆蓋系統與App防護」）。App 會自行更新。

## 系統需求

- macOS 14.0 (Sonoma) 或以上版本，Apple Silicon 和 Intel
- 需要**輔助使用**權限。自 macOS 27 起，這項權限改稱**裝置控制和資料取用**，自 27.3 起改稱**覆蓋系統與App防護**。macOS 只允許擁有這項權限的 App 移動其他 App 的視窗和調整視窗大小。本 App 只會讀取和變更視窗的位置與大小

## 建置

```sh
make build     # 透過 Xcode 建置（警告視為錯誤）
make test      # 各層的測試 — Domain、DataLayer、Presentation。不會啟動 App
make app-test  # 需要 App 的測試 — App 會短暫啟動
make check     # 編譯器無法檢查的部分 — 層的邊界、專案檔、字串目錄（在 build 之後執行）
```

簽署和 App 識別設定不在儲存庫中。第一次建置前，請複製範例檔案，並填入你自己的 Apple Developer 團隊 ID 和 Bundle ID。沒有這個檔案時，建置會停在 `Unable to open base configuration reference file ... Signing.xcconfig`。

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

網站位址和版權資訊可以不填。留空時，App 中不會有網站連結和版權資訊。沒有圖像素材時，App 會使用系統的通用圖像，選單列則使用系統符號。

如果變更了 App 名稱（`BRAND_NAME`），Xcode 打開專案時會把共享 scheme（`Waffle.xcodeproj/xcshareddata/xcschemes/`）中的 App 名稱也改成新名稱。這是預期中的行為，不需要提交。

## 架構

```
Waffle/                    App target
├── App/                   進入點和組合根。沒有任何東西依賴它
├── Views/                 SwiftUI、AppKit 畫面。只知道 Presentation
└── Resources/             字串目錄、開放原始碼授權原文
WaffleTests/               需要 App 的測試
Packages/WaffleKit/        每層一個模組（Swift 套件）
├── Sources/Domain/        規則和使用案例 — 網格計算、視窗放置、設定、佈局列表 — 以及 Port。
│                          只用 Foundation（以及 CoreGraphics 的座標值）
├── Sources/DataLayer/     Port 的實作 — 輔助使用（AX）、螢幕、快速鍵、設定及其儲存格式、登入項目
├── Sources/Presentation/  視圖模型和畫面繪製的值。只呼叫使用案例，不知道 UI 框架
└── Tests/                 各層的測試 — 不需要 App 就能執行
```

相依性只從外向內——DataLayer → Domain ← Presentation。各層是獨立的模組，反向的 import 無法通過編譯；編譯器看不到的界線（畫面只用 Presentation、Domain 只用 Foundation 等）由 `make check` 檢查。負責檢查的是 `scripts/check_layers.py`（規則在 `scripts/architecture-rules.json`，本 App 各層的位置在 `architecture.json`），偏離規則之處連同原因逐條記錄在 `scripts/architecture-exceptions.json` 中。哪個 Port 由哪個實作提供，只有 `App/CompositionRoot.swift` 這一處知道。輔助使用 API 的呼叫不會離開 `DataLayer`。

標準是在 Swift 6 嚴格並行檢查下零警告。不會靠關閉警告的設定來繞過。

## 使用的函式庫

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — 全域快速鍵
