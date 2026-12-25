<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="와플"></p>

<h1 align="center">와플 — 가장 쉽고 강력한 윈도우 매니저</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/ko/">웹사이트</a> · <a href="https://hobbyworker.me/ko/projects/waffle/">블로그</a> · <a href="mailto:support@hobbyworker.me">문의</a></p>

<p align="center"><a href="../README.md">English</a> · <b>한국어</b> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

와플은 격자로 창을 정리하는 macOS 메뉴바 앱입니다. 단축키로 격자를 띄우고 칸을 고르면
앞 창이 그 영역에 정확히 맞춰지고, 자주 쓰는 배치는 단축키 하나에 저장해 둘 수 있습니다.

![와플로 창 넷을 정리하는 모습 — 셋은 격자 패널로, 넷째는 화면 모서리로 끌어서](../.github/waffle-macos.gif)

이 저장소의 소스는 MIT 라이선스입니다. 배포되는 앱의 일부 — 아이콘, 설정 창의 면 하나,
업데이트 — 는 여기 들어 있지 않습니다.

## 기능

- **격자 패널** — 열·행을 1~12 까지 정하고 칸을 눌러 창을 놓습니다. 격자는 그 화면의 작업
  영역을 그대로 줄인 그림이라, 보이는 칸이 곧 창이 놓일 자리입니다
- **배치 단축키** — 이름·격자 영역·키 조합을 저장해 두면 패널 없이 창이 그 자리로 갑니다
- **화면 순환** — 같은 배치 단축키를 다시 누르면 다음 모니터의 같은 자리로 건너갑니다
- **모서리** — 창을 끌어 화면 모서리에서 잠깐 멈추면 정해 둔 자리들이 펼쳐지고, 그 위에서 놓으면 창이 그
  영역에 맞춰집니다
- **여백** — 화면 가장자리와 창 사이 간격을 따로 켜고 끕니다
- **패널을 닫을 때까지 열어 두면** 창을 하나씩 차례로 맞출 수 있고, 패널이 앞 창을 따라
  갑니다
- **불투명도** — 격자와 그 바깥을 따로 정합니다
- **설정 내보내기 · 가져오기 · 초기화** (배치 목록과 단축키 포함)
- 메뉴바 앱, 로그인 시 자동 실행, Dock 아이콘 선택, 라이트·다크, 22개 언어

## macOS와 Windows

와플은 macOS와 Windows에서 돌아갑니다. 같은 기능을 각 운영체제에 맞게 따로 만들었습니다.

| 저장소 | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## 다운로드

[Releases](https://github.com/hobbyworker/WaffleApple/releases/latest)에서 DMG를 받아 열고 **Waffle.app**을 응용 프로그램 폴더로 끌어다 놓습니다. 처음 열면 손쉬운 사용 권한(macOS 27부터는 기기 제어 및 데이터 접근, 27.3부터는 시스템 및 앱 보호 기능 오버라이드)을 켜 달라고 안내합니다. 업데이트는 앱이 스스로 합니다.

## 요구 사항

- macOS 14.0 (Sonoma) 이상, Apple Silicon · Intel
- **손쉬운 사용 권한**이 필요합니다. 같은 권한의 이름이 macOS 27부터는 **기기 제어 및
  데이터 접근**, 27.3부터는 **시스템 및 앱 보호 기능 오버라이드**입니다. 다른 앱의 창을
  옮기고 크기를 바꾸는 일을 macOS 가 그 권한이 있는 앱에만 허락합니다. 앱은 창의 위치와
  크기만 읽고 바꿉니다

## 빌드

```sh
make build     # Xcode 빌드 (경고를 에러로 취급한다)
make test      # 층의 테스트 — Domain · DataLayer · Presentation. 앱을 띄우지 않는다
make app-test  # 앱이 있어야 하는 테스트 — 앱이 잠깐 뜬다
make check     # 컴파일러가 못 지키는 것 — 층의 경계 · 프로젝트 파일 · 카탈로그 (build 뒤에)
```

서명과 앱 정체성 설정은 저장소에 없습니다. 처음 빌드하기 전에 예시 파일을 복사해 자신의
Apple Developer 팀 ID와 번들 ID를 적어 주세요. 이 파일이 없으면 빌드가
`Unable to open base configuration reference file ... Signing.xcconfig` 에서 멈춥니다.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

사이트 주소 · 저작권 줄은 없어도 됩니다. 비워 두면 사이트 링크와 저작권 줄이 빠집니다.
아이콘 그림이 없으면 시스템 기본 아이콘을, 메뉴바는 시스템 기호를 씁니다.

앱 이름(`BRAND_NAME`)을 바꾸면 Xcode가 프로젝트를 열 때 공유 스킴
(`Waffle.xcodeproj/xcshareddata/xcschemes/`) 안의 앱 이름도 그것으로 고쳐 둡니다. 예상된 일이고
커밋할 필요는 없습니다.

## 구조

```
Waffle/                    앱 타깃
├── App/                   진입점과 컴포지션 루트. 아무것도 이것에 기대지 않는다
├── Views/                 SwiftUI · AppKit 화면. Presentation 만 안다
└── Resources/             문자열 카탈로그, 오픈소스 라이선스 원문
WaffleTests/               앱이 있어야 하는 테스트
Packages/WaffleKit/        층마다 모듈 하나 (Swift 패키지)
├── Sources/Domain/        규칙과 유스케이스 — 격자 계산 · 배치 · 설정 · 배치 목록 — 그리고 포트.
│                          Foundation(과 CoreGraphics 의 좌표 값)만 쓴다
├── Sources/DataLayer/     포트의 구현 — 손쉬운 사용(AX) · 화면 · 단축키 · 설정과 그 저장 형식 · 로그인 항목
├── Sources/Presentation/  뷰 모델과 화면이 그리는 값. 유스케이스만 부르고, UI 프레임워크를 모른다
└── Tests/                 층마다의 테스트 — 앱 없이 돈다
```

의존은 바깥에서 안으로만 흐릅니다 — DataLayer → Domain ← Presentation. 층이 모듈로
나뉘어 있어 거꾸로 가는 import 는 컴파일되지 않고, 컴파일러가 보지 못하는 선(화면은
Presentation 만, Domain 은 Foundation 만 쓰는 것 등)은 `make check` 가 봅니다 — 그 선을 보는 것은
`scripts/check_layers.py`(규칙은 `scripts/architecture-rules.json`, 이 앱의 층의 자리는 `architecture.json`)이고,
규칙에서 벗어난 곳은 이유와 함께 `scripts/architecture-exceptions.json` 에 하나씩 적혀 있습니다. 어떤 구현이
어떤 포트 뒤에 서는지는 `App/CompositionRoot.swift` 한 곳만 압니다. 손쉬운 사용 API 호출은
`DataLayer` 밖으로 나가지 않습니다.

Swift 6 엄격 동시성에 경고 0 이 기준입니다. 경고를 끄는 설정으로 우회하지 않습니다.

## 쓰는 것

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — 전역 단축키
