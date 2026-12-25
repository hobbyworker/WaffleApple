<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — der einfachste und stärkste Fenstermanager</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/de/">Website</a> · <a href="https://hobbyworker.me/de/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Kontakt</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <b>Deutsch</b> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle ist eine Menüleisten-App für macOS, die Fenster in einem Raster anordnet. Ein Kurzbefehl ruft
das Raster auf, und sobald du Felder wählst, passt sich das aktive Fenster genau in diesen Bereich
ein. Layouts, die du oft brauchst, lassen sich jeweils unter einem eigenen Kurzbefehl sichern.

![Mit Waffle werden vier Fenster angeordnet – drei über das Raster-Panel, das vierte durch Ziehen in eine Bildschirmecke](../.github/waffle-macos.gif)

Der Quellcode in diesem Repository steht unter der MIT-Lizenz. Einige Teile der ausgelieferten App
sind darin nicht enthalten – die Symbole, ein Bereich des Einstellungsfensters und die Updates.

## Funktionen

- **Raster-Panel** – 1 bis 12 Spalten und Zeilen; ein Klick auf ein Feld setzt das Fenster dorthin.
  Das Raster ist der Arbeitsbereich dieses Bildschirms, maßstabsgetreu verkleinert – die Felder, die
  du siehst, sind genau die Plätze, an denen das Fenster landet
- **Layout-Kurzbefehle** – hast du einen Namen, einen Rasterbereich und eine Tastenkombination
  gesichert, geht das Fenster ohne Panel direkt an diese Stelle
- **Bildschirmwechsel** – drückst du denselben Layout-Kurzbefehl erneut, springt das Fenster an
  dieselbe Stelle auf dem nächsten Bildschirm
- **Ecken** – ziehst du ein Fenster in eine Bildschirmecke und hältst kurz inne, fächern sich die
  festgelegten Plätze auf; lässt du das Fenster über einem davon los, füllt es diesen Bereich
- **Abstände** – zu den Bildschirmrändern und zwischen den Fenstern, getrennt ein- und ausschaltbar
- **Panel geöffnet lassen**, bis du es schließt, und ein Fenster nach dem anderen einpassen; das
  Panel folgt dem aktiven Fenster
- **Deckkraft** – für das Raster und alles darum herum getrennt einstellbar
- **Einstellungen exportieren, importieren und zurücksetzen**, samt Layouts und ihren Kurzbefehlen
- Menüleisten-App, automatischer Start bei der Anmeldung, Dock-Symbol nach Wahl, hell und dunkel,
  22 Sprachen

## macOS und Windows

Waffle läuft unter macOS und Windows. Jede Ausgabe ist eigens für ihr System gebaut – mit denselben Funktionen.

| Repository | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Download

Lade das DMG unter [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) herunter, öffne es und zieh **Waffle.app** in den Ordner „Programme“. Beim ersten Start führt dich die App durch das Aktivieren der Berechtigung „Bedienungshilfen“ (ab macOS 27 „Gerätesteuerung und Datenzugriff“, ab 27.3 „Umgehen von Schutzfunktionen für System und Apps“). Die App hält sich selbst aktuell.

## Voraussetzungen

- macOS 14.0 (Sonoma) oder neuer, Apple Silicon und Intel
- Die Berechtigung **Bedienungshilfen** ist erforderlich; ab macOS 27 heißt dieselbe Berechtigung
  **Gerätesteuerung und Datenzugriff**, ab 27.3
  **Umgehen von Schutzfunktionen für System und Apps**. macOS erlaubt nur Apps mit dieser Berechtigung, die Fenster
  anderer Apps zu bewegen und ihre Größe zu ändern. Die App liest und ändert ausschließlich Position
  und Größe von Fenstern

## Bauen

```sh
make build     # Build mit Xcode (Warnungen gelten als Fehler)
make test      # Tests der Schichten – Domain, DataLayer, Presentation. Die App wird nicht gestartet
make app-test  # Tests, die die App brauchen – die App startet kurz
make check     # was der Compiler nicht absichern kann – Schichtgrenzen, Projektdatei, Kataloge (nach build)
```

Die Einstellungen für Signatur und Identität der App liegen nicht im Repository. Kopiere vor dem
ersten Build die Beispieldatei und trage deine Apple-Developer-Team-ID und eine eigene Bundle-ID
ein. Ohne diese Datei bricht der Build mit
`Unable to open base configuration reference file ... Signing.xcconfig` ab.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Website-Adresse und Copyright-Zeile sind optional. Bleiben sie leer, entfallen die Links zur Website
und die Copyright-Zeile. Ohne Symbolgrafik erhält die App das Standardsymbol des Systems, und in der
Menüleiste erscheint ein Systemsymbol.

Gibst du der App einen anderen Namen (`BRAND_NAME`), schreibt Xcode beim Öffnen des Projekts auch
den App-Namen im geteilten Schema (`Waffle.xcodeproj/xcshareddata/xcschemes/`) entsprechend um. Das
ist zu erwarten; committen musst du es nicht.

## Aufbau

```
Waffle/                    das App-Target
├── App/                   Einstiegspunkt und Composition Root. Nichts hängt davon ab
├── Views/                 Oberflächen in SwiftUI und AppKit. Sie kennen nur Presentation
└── Resources/             String-Katalog, Open-Source-Lizenztexte im Original
WaffleTests/               Tests, die die App selbst brauchen
Packages/WaffleKit/        ein Modul pro Schicht (ein Swift-Paket)
├── Sources/Domain/        Regeln und Use Cases – Rasterberechnung, Platzierung, Einstellungen, Layoutliste –
│                          und die Ports. Nur Foundation (und die Koordinatenwerte von CoreGraphics)
├── Sources/DataLayer/     Implementierungen der Ports – Bedienungshilfen (AX), Bildschirme, Kurzbefehle,
│                          Einstellungen und ihr Speicherformat, Anmeldeobjekt
├── Sources/Presentation/  View-Models und die Werte, die die Oberflächen zeichnen. Nur Use Cases, kein UI-Framework
└── Tests/                 Tests jeder Schicht; sie laufen ohne die App
```

Abhängigkeiten zeigen nur von außen nach innen – DataLayer → Domain ← Presentation. Weil die
Schichten Module sind, kompiliert ein Import in die falsche Richtung nicht. Die Grenzen, die der
Compiler nicht sieht (die Oberflächen nutzen nur Presentation, Domain nur Foundation und so weiter),
prüft `make check` mit `scripts/check_layers.py`; die Regeln stehen in
`scripts/architecture-rules.json`, die Schichten dieser App in `architecture.json`. Jede Stelle, an
der die App von den Regeln abweicht, ist mit Begründung in `scripts/architecture-exceptions.json`
aufgeführt. Nur `App/CompositionRoot.swift` weiß, welche Implementierung hinter welchem Port steht.
Aufrufe der Bedienungshilfen-API verlassen `DataLayer` nie.

Maßstab sind null Warnungen unter Swift 6 mit strikter Concurrency-Prüfung. Warnungen werden nicht
durch Einstellungen umgangen, die sie abschalten.

## Verwendete Pakete

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) – globale Kurzbefehle
