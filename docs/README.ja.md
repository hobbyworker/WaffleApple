<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — いちばん簡単で強力なウインドウマネージャ</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/ja/">ウェブサイト</a> · <a href="https://hobbyworker.me/ja/projects/waffle/">ブログ</a> · <a href="mailto:support@hobbyworker.me">お問い合わせ</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <b>日本語</b> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffleは、グリッドでウインドウを整理するmacOSのメニューバーアプリです。ショートカットでグリッドを表示してマスを選ぶと、最前面のウインドウがその範囲にぴったり収まります。よく使うレイアウトは、ショートカット1つに登録しておけます。

![Waffleで4つのウインドウを整理する様子 — 3つはグリッドパネルで、4つ目は画面の隅へドラッグして](../.github/waffle-macos.gif)

このリポジトリのソースはMITライセンスです。配布しているアプリの一部（アイコン、設定ウインドウのページの1つ、アップデート機能）は、ここには含まれていません。

## 機能

- **グリッドパネル**：列と行を1〜12の範囲で決め、マスをクリックしてウインドウを配置します。グリッドはその画面の作業領域をそのまま縮小して描いたものなので、見えているマスがウインドウの置かれる位置になります
- **レイアウトショートカット**：名前・グリッドの範囲・キーの組み合わせを保存しておくと、パネルを出さずにウインドウがその位置へ移動します
- **画面の循環**：同じレイアウトショートカットをもう一度押すと、ウインドウが次のディスプレイの同じ位置へ移ります
- **コーナー**：ウインドウをドラッグして画面の隅で少し止めると、設定しておいた場所が並んで表示されます。そのどれかの上で放すと、ウインドウがその範囲に収まります
- **余白**：画面の端の余白とウインドウ同士の間隔を、それぞれオン/オフできます
- **閉じるまでパネルを開いたままにする**と、ウインドウを1つずつ順に合わせられます。パネルは最前面のウインドウについていきます
- **不透明度**：グリッドとその外側を別々に設定できます
- **設定の書き出し・読み込み・リセット**（レイアウトの一覧とショートカットを含む）
- メニューバーアプリ、ログイン時の自動起動、Dockアイコンの表示切り替え、ライト/ダークモード、22言語

## macOSとWindows

WaffleはmacOSとWindowsで動きます。同じ機能を、それぞれのOSに合わせて別々に作っています。

| リポジトリ | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## ダウンロード

[Releases](https://github.com/hobbyworker/WaffleApple/releases/latest)からDMGをダウンロードして開き、**Waffle.app**をアプリケーションフォルダにドラッグします。初めて開くと、アクセシビリティの権限（macOS 27以降は「デバイスの制御とデータへのアクセス」、27.3以降は「システムとアプリの保護の上書き」）をオンにするよう案内します。アップデートはアプリが自動で行います。

## 動作環境

- macOS 14.0（Sonoma）以降、Apple Silicon・Intel
- **アクセシビリティ**の権限が必要です。同じ権限の名前が、macOS 27以降は**デバイスの制御とデータへのアクセス**、27.3以降は**システムとアプリの保護の上書き**になります。ほかのアプリのウインドウを移動したりサイズを変えたりすることを、macOSはこの権限を持つアプリにしか許可しません。このアプリが読み取って変更するのは、ウインドウの位置とサイズだけです

## ビルド

```sh
make build     # Xcodeでビルド（警告はエラーとして扱う）
make test      # レイヤーのテスト — Domain・DataLayer・Presentation。アプリは起動しない
make app-test  # アプリが必要なテスト — アプリが短時間起動する
make check     # コンパイラでは検査できないもの — レイヤーの境界・プロジェクトファイル・カタログ（buildのあとに）
```

署名とアプリの識別情報の設定は、リポジトリにはありません。初めてビルドする前にサンプルファイルをコピーし、自分のApple DeveloperチームIDとバンドルIDを記入してください。このファイルがないと、ビルドは`Unable to open base configuration reference file ... Signing.xcconfig`で止まります。

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

サイトのアドレスと著作権表示はなくてもかまいません。空のままにすると、サイトへのリンクと著作権表示が省かれます。アイコンの画像がなければ、アプリにはシステムの汎用アイコンが、メニューバーにはシステムのシンボルが使われます。

アプリの名前（`BRAND_NAME`）を変えると、Xcodeはプロジェクトを開くときに、共有スキーム（`Waffle.xcodeproj/xcshareddata/xcschemes/`）内のアプリ名もその名前に書き換えます。これは想定どおりの動作なので、コミットする必要はありません。

## 構成

```
Waffle/                    アプリのターゲット
├── App/                   エントリポイントとコンポジションルート。これに依存するものはない
├── Views/                 SwiftUI・AppKitの画面。Presentationだけを知っている
└── Resources/             文字列カタログ、オープンソースライセンスの原文
WaffleTests/               アプリが必要なテスト
Packages/WaffleKit/        レイヤーごとに1つのモジュール（Swiftパッケージ）
├── Sources/Domain/        規則とユースケース — グリッドの計算・配置・設定・レイアウトの一覧 — とポート。
│                          Foundation（とCoreGraphicsの座標の値）だけを使う
├── Sources/DataLayer/     ポートの実装 — アクセシビリティ（AX）・画面・ショートカット・設定とその保存形式・ログイン項目
├── Sources/Presentation/  ビューモデルと画面が描く値。ユースケースだけを呼び、UIフレームワークを知らない
└── Tests/                 レイヤーごとのテスト — アプリなしで実行される
```

依存関係は外側から内側へだけ向かいます — DataLayer → Domain ← Presentation。レイヤーがモジュールに分かれているので、逆向きのimportはコンパイルできません。コンパイラには見えない境界（画面はPresentationだけを、DomainはFoundationだけを使う、など）は`make check`が検査します。検査を担うのは`scripts/check_layers.py`で（規則は`scripts/architecture-rules.json`、このアプリのレイヤーの配置は`architecture.json`）、規則から外れている箇所は、理由とともに`scripts/architecture-exceptions.json`に1つずつ記載しています。どのポートの背後にどの実装があるかを知っているのは、`App/CompositionRoot.swift`の1か所だけです。アクセシビリティAPIの呼び出しは、`DataLayer`の外に出ません。

Swift 6の厳格な並行性チェックのもとで、警告ゼロを基準にしています。警告を無効にする設定で回避することはありません。

## 使用ライブラリ

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — グローバルショートカット
