<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — den enklaste och kraftfullaste fönsterhanteraren</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/sv/">Webbplats</a> · <a href="https://hobbyworker.me/en/projects/waffle/">Blogg</a> · <a href="mailto:support@hobbyworker.me">Kontakt</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <b>Svenska</b> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle är en menyradsapp för macOS som ordnar fönster i ett rutnät. Ett kortkommando tar fram
rutnätet, och när du väljer rutor passar det främre fönstret in exakt i det området. Layouter som du
använder ofta kan du spara, var och en under ett eget kortkommando.

![Fyra fönster ordnas med Waffle – tre med rutnätspanelen, det fjärde genom att dras till ett hörn av skärmen](../.github/waffle-macos.gif)

Källkoden i det här arkivet är MIT-licensierad. Några delar av den distribuerade appen finns inte
med här – symbolerna, en panel i inställningsfönstret och uppdateringarna.

## Funktioner

- **Rutnätspanel** – 1 till 12 kolumner och rader; klicka på en ruta för att placera fönstret där.
  Rutnätet är skärmens arbetsyta återgiven i skala, så rutorna du ser är exakt de platser där
  fönstret hamnar
- **Layoutkortkommandon** – spara ett namn, ett rutnätsområde och en tangentkombination, så flyttas
  fönstret dit utan att panelen visas
- **Skärmväxling** – tryck på samma layoutkortkommando igen, så hoppar fönstret till samma plats på
  nästa bildskärm
- **Hörn** – dra ett fönster till ett hörn av skärmen och stanna en kort stund, så visas de platser
  du har ställt in; släpp det över en av dem, så fyller fönstret det området
- **Marginaler** – vid skärmkanterna och mellan fönstren; båda slås på och av var för sig
- **Håll panelen öppen** tills du stänger den och passa in ett fönster i taget; panelen följer det
  främre fönstret
- **Opacitet** – ställs in separat för rutnätet och för allt runt omkring
- **Exportera, importera och återställ inställningar**, layouter och deras kortkommandon inräknade
- Menyradsapp, start vid inloggning, valfri symbol i Dock, ljust och mörkt, 22 språk

## macOS och Windows

Waffle finns för macOS och Windows. Varje utgåva är byggd separat för sitt system, med samma funktioner.

| Repo | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Hämta

Hämta DMG-filen från [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), öppna den och dra **Waffle.app** till mappen Appar. Vid första starten guidar appen dig genom att slå på behörigheten Hjälpmedel (från macOS 27 Enhetskontroll och dataåtkomst, från 27.3 Förbigå skydd för system och appar). Appen uppdaterar sig själv.

## Krav

- macOS 14.0 (Sonoma) eller senare, Apple Silicon och Intel
- Behörigheten **Hjälpmedel** krävs; från och med macOS 27 heter samma behörighet
  **Enhetskontroll och dataåtkomst** och från och med 27.3
  **Förbigå skydd för system och appar**. macOS låter bara appar med den behörigheten flytta och ändra
  storlek på andra appars fönster. Appen läser och ändrar bara fönstrens position och storlek

## Bygga

```sh
make build     # bygger via Xcode (varningar räknas som fel)
make test      # lagrens tester – Domain, DataLayer, Presentation. Appen startas inte
make app-test  # tester som behöver appen – den startas en kort stund
make check     # det som kompilatorn inte kan upprätthålla – lagergränser, projektfil, kataloger (efter build)
```

Inställningar för signering och appens identitet finns inte i arkivet. Kopiera exempelfilen innan du
bygger första gången och fyll i ditt eget team-ID från Apple Developer och ett eget bundle-ID. Utan
den filen stannar bygget vid
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Webbplatsadressen och copyrightraden är valfria. Lämnas de tomma blir det inga länkar till
webbplatsen och ingen copyrightrad. Utan symbolbild får appen systemets standardsymbol, och
menyraden en systemsymbol.

Ger du appen ett annat namn (`BRAND_NAME`) ändrar Xcode, när projektet öppnas, också appnamnet i det
delade schemat (`Waffle.xcodeproj/xcshareddata/xcschemes/`) till det nya namnet. Det är väntat, och
du behöver inte checka in ändringen.

## Struktur

```
Waffle/                    appens target
├── App/                   startpunkt och composition root. Inget är beroende av den
├── Views/                 vyer i SwiftUI och AppKit. De känner bara till Presentation
└── Resources/             strängkatalog, licenstexter för öppen källkod i original
WaffleTests/               tester som behöver själva appen
Packages/WaffleKit/        en modul per lager (ett Swift-paket)
├── Sources/Domain/        reglerna och användningsfallen – rutnätsberäkning, placering, inställningar,
│                          layoutlistan – och portarna. Bara Foundation (och koordinatvärdena från CoreGraphics)
├── Sources/DataLayer/     portarnas implementationer – hjälpmedel (AX), skärmar, kortkommandon, inställningar
│                          och hur de lagras, inloggningsobjekt
├── Sources/Presentation/  vymodeller och värdena som vyerna ritar. Bara användningsfall, inget UI-ramverk
└── Tests/                 varje lagers tester, som körs utan appen
```

Beroenden går bara utifrån och in – DataLayer → Domain ← Presentation. Lagren är moduler, så en
import som pekar åt fel håll kompilerar inte. Gränserna som kompilatorn inte ser (vyerna använder
bara Presentation, Domain bara Foundation och så vidare) upprätthålls av `make check` med
`scripts/check_layers.py`; reglerna finns i `scripts/architecture-rules.json` och den här appens
lager i `architecture.json`. Varje ställe där appen avviker från reglerna står med sitt skäl i
`scripts/architecture-exceptions.json`. Bara `App/CompositionRoot.swift` vet vilken implementation
som står bakom vilken port. Anrop till hjälpmedels-API:t lämnar aldrig `DataLayer`.

Ribban är noll varningar med Swift 6 och strikt samtidighetskontroll. Varningar kringgås inte med
inställningar som stänger av dem.

## Paket som används

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) – globala kortkommandon
