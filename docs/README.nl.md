<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — de eenvoudigste en krachtigste vensterbeheerder</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/nl/">Website</a> · <a href="https://hobbyworker.me/en/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contact</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <b>Nederlands</b> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle is een menubalkapp voor macOS die vensters op een raster schikt. Met een sneltoets roep je
het raster op; kies je vakjes, dan past het actieve venster precies in dat gebied. Indelingen die je
vaak gebruikt, bewaar je elk onder een eigen sneltoets.

![Vier vensters geschikt met Waffle — drie met het rasterpaneel, het vierde door het naar een hoek van het scherm te slepen](../.github/waffle-macos.gif)

De broncode in deze repository valt onder de MIT-licentie. Een paar onderdelen van de uitgebrachte
app zitten er niet in — de symbolen, één paneel van het instellingenvenster en de updates.

## Functies

- **Rasterpaneel** — 1 tot 12 kolommen en rijen; klik op een vakje om het venster daar te plaatsen.
  Het raster is het werkgebied van dat scherm, op schaal verkleind, dus de vakjes die je ziet zijn
  precies de plekken waar het venster terechtkomt
- **Indelingssneltoetsen** — bewaar een naam, een gebied op het raster en een toetscombinatie, en
  het venster gaat zonder paneel naar die plek
- **Doorschakelen tussen schermen** — druk nogmaals op dezelfde indelingssneltoets en het venster
  springt naar dezelfde plek op het volgende scherm
- **Hoeken** — sleep een venster naar een hoek van het scherm en wacht even: de plekken die je hebt
  ingesteld, waaieren uit; laat het venster boven een ervan los en het vult dat gebied
- **Marges** — langs de schermranden en tussen vensters, elk apart aan en uit te zetten
- **Houd het paneel open** tot je het sluit en plaats het ene venster na het andere; het paneel
  volgt het actieve venster
- **Dekking** — apart in te stellen voor het raster en voor alles eromheen
- **Instellingen exporteren, importeren en herstellen**, inclusief indelingen en hun sneltoetsen
- Menubalkapp, automatisch openen bij inloggen, Docksymbool naar keuze, licht en donker, 22 talen

## macOS en Windows

Waffle draait op macOS en Windows. Elke editie is apart gebouwd voor het eigen systeem, met dezelfde functies.

| Repository | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Download

Download de DMG via [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), open hem en sleep **Waffle.app** naar de map Apps. Bij de eerste start helpt de app je de toestemming Toegankelijkheid aan te zetten (vanaf macOS 27 Apparaatbeheer en gegevenstoegang, vanaf 27.3 Opheffing systeem- en appbeveiliging). De app werkt zichzelf bij.

## Vereisten

- macOS 14.0 (Sonoma) of nieuwer, Apple Silicon en Intel
- De toestemming **Toegankelijkheid** is vereist; vanaf macOS 27 heet dezelfde toestemming
  **Apparaatbeheer en gegevenstoegang** en vanaf 27.3
  **Opheffing systeem- en appbeveiliging**. macOS staat alleen apps met die toestemming toe om vensters
  van andere apps te verplaatsen en het formaat ervan te wijzigen. De app leest en wijzigt alleen de
  positie en grootte van vensters

## Bouwen

```sh
make build     # bouwt via Xcode (waarschuwingen gelden als fouten)
make test      # tests van de lagen — Domain, DataLayer, Presentation. De app wordt niet gestart
make app-test  # tests die de app nodig hebben — de app start even
make check     # wat de compiler niet kan bewaken — laaggrenzen, projectbestand, catalogi (na build)
```

Instellingen voor ondertekening en de identiteit van de app staan niet in de repository. Kopieer
vóór je eerste build het voorbeeldbestand en vul je eigen team-ID van Apple Developer en een eigen
bundle-ID in. Zonder dat bestand stopt de build bij
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Het websiteadres en de copyrightregel zijn optioneel. Blijven ze leeg, dan ontbreken de links naar
de website en de copyrightregel. Zonder symboolafbeelding krijgt de app het standaardsymbool van het
systeem, en de menubalk een systeemsymbool.

Geef je de app een andere naam (`BRAND_NAME`), dan past Xcode bij het openen van het project ook de
appnaam in het gedeelde schema (`Waffle.xcodeproj/xcshareddata/xcschemes/`) daarop aan. Dat is te
verwachten; je hoeft het niet te committen.

## Structuur

```
Waffle/                    het app-target
├── App/                   startpunt en composition root. Niets hangt hiervan af
├── Views/                 schermen in SwiftUI en AppKit. Ze kennen alleen Presentation
└── Resources/             stringcatalogus, oorspronkelijke teksten van de opensourcelicenties
WaffleTests/               tests die de app zelf nodig hebben
Packages/WaffleKit/        één module per laag (een Swift-pakket)
├── Sources/Domain/        de regels en use cases — rasterberekening, plaatsing, instellingen, de lijst met
│                          indelingen — en de ports. Alleen Foundation (en de coördinaatwaarden van CoreGraphics)
├── Sources/DataLayer/     de implementaties van de ports — toegankelijkheid (AX), schermen, sneltoetsen,
│                          instellingen en hoe ze worden opgeslagen, inlogonderdeel
├── Sources/Presentation/  viewmodellen en de waarden die de schermen tekenen. Alleen use cases, geen UI-framework
└── Tests/                 de tests van elke laag, die zonder de app draaien
```

Afhankelijkheden lopen alleen van buiten naar binnen — DataLayer → Domain ← Presentation. De lagen
zijn modules, dus een import die de verkeerde kant op wijst, compileert niet. De grenzen die de
compiler niet ziet (de schermen gebruiken alleen Presentation, Domain alleen Foundation, enzovoort)
bewaakt `make check` met `scripts/check_layers.py`; de regels staan in
`scripts/architecture-rules.json`, de lagen van deze app in `architecture.json`. Elke plek waar de
app van de regels afwijkt, staat met de reden erbij in `scripts/architecture-exceptions.json`.
Alleen `App/CompositionRoot.swift` weet welke implementatie achter welke port staat. Aanroepen van
de toegankelijkheids-API komen nooit buiten `DataLayer`.

De norm is nul waarschuwingen onder Swift 6 met strikte concurrencycontrole. Waarschuwingen worden
niet omzeild met instellingen die ze uitzetten.

## Gebruikte pakketten

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — globale sneltoetsen
