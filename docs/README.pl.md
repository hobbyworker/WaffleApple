<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — najprostszy i najpotężniejszy menedżer okien</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/pl/">Strona</a> · <a href="https://hobbyworker.me/pl/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Kontakt</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <b>Polski</b> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle to aplikacja na pasku menu macOS, która układa okna według siatki. Skrót klawiszowy wyświetla
siatkę, a po wybraniu pól aktywne okno dokładnie wypełnia ich obszar. Często używane układy można
zachować, każdy pod własnym skrótem.

![Waffle układa cztery okna — trzy za pomocą panelu siatki, czwarte przez przeciągnięcie do rogu ekranu](../.github/waffle-macos.gif)

Kod źródłowy w tym repozytorium jest dostępny na licencji MIT. Kilku części rozpowszechnianej
aplikacji tu nie ma — ikon, jednej sekcji okna ustawień i uaktualnień.

## Funkcje

- **Panel siatki** — od 1 do 12 kolumn i wierszy; kliknięcie pola umieszcza w nim okno. Siatka to
  obszar roboczy danego ekranu odwzorowany w skali, więc widoczne pola to dokładnie te miejsca, w
  których stanie okno
- **Skróty układów** — zachowaj nazwę, obszar siatki i kombinację klawiszy, a okno trafi na to
  miejsce bez otwierania panelu
- **Przełączanie ekranów** — ponowne naciśnięcie tego samego skrótu układu przenosi okno w to samo
  miejsce na następnym monitorze
- **Narożniki** — przeciągnij okno do rogu ekranu i zatrzymaj się na chwilę, a rozwiną się ustawione
  wcześniej miejsca; upuść okno nad jednym z nich, a wypełni ono ten obszar
- **Marginesy** — przy krawędziach ekranu i między oknami, włączane i wyłączane osobno
- **Zostaw panel otwarty**, dopóki go nie zamkniesz, i dopasowuj okna jedno po drugim; panel podąża
  za aktywnym oknem
- **Krycie** — ustawiane osobno dla siatki i dla wszystkiego wokół niej
- **Eksport, import i reset ustawień**, łącznie z układami i ich skrótami
- Aplikacja na pasku menu, otwieranie podczas logowania, opcjonalna ikona w Docku, tryb jasny i
  ciemny, 22 języki

## macOS i Windows

Waffle działa w systemach macOS i Windows. Każda edycja powstała osobno dla swojego systemu, z tymi samymi funkcjami.

| Repozytorium | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Pobieranie

Pobierz plik DMG z [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), otwórz go i przeciągnij **Waffle.app** do folderu Aplikacje. Przy pierwszym uruchomieniu aplikacja przeprowadzi Cię przez włączenie uprawnienia Dostępność (od macOS 27: Sterowanie urządzeniami i dostęp do danych, od wersji 27.3: Obejście ochrony systemowej i aplikacji). Aplikacja sama się uaktualnia.

## Wymagania

- macOS 14.0 (Sonoma) lub nowszy, Apple Silicon i Intel
- Wymagane jest uprawnienie **Dostępność**; od macOS 27 to samo uprawnienie nazywa się
  **Sterowanie urządzeniami i dostęp do danych**, a od wersji 27.3
  **Obejście ochrony systemowej i aplikacji**. macOS pozwala przenosić okna innych aplikacji i
  zmieniać ich rozmiar tylko aplikacjom, które mają to uprawnienie. Aplikacja odczytuje i zmienia
  wyłącznie położenie i rozmiar okien

## Kompilacja

```sh
make build     # kompilacja w Xcode (ostrzeżenia są traktowane jako błędy)
make test      # testy warstw — Domain, DataLayer, Presentation. Aplikacja nie jest uruchamiana
make app-test  # testy wymagające aplikacji — aplikacja uruchamia się na chwilę
make check     # to, czego kompilator nie upilnuje — granice warstw, plik projektu, katalogi (po build)
```

Ustawień podpisywania i tożsamości aplikacji nie ma w repozytorium. Przed pierwszą kompilacją
skopiuj plik przykładowy i wpisz w nim identyfikator swojego zespołu Apple Developer (Team ID) oraz
własny bundle ID. Bez tego pliku kompilacja zatrzymuje się na komunikacie
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Adres strony i informacja o prawach autorskich są opcjonalne. Jeśli zostaną puste, nie będzie
odnośników do strony ani informacji o prawach autorskich. Bez grafiki ikony aplikacja otrzymuje
ogólną ikonę systemu, a pasek menu — symbol systemowy.

Jeśli nadasz aplikacji inną nazwę (`BRAND_NAME`), Xcode przy otwieraniu projektu zmieni na nią także
nazwę aplikacji we współdzielonym schemacie (`Waffle.xcodeproj/xcshareddata/xcschemes/`). To
spodziewane zachowanie; nie trzeba tego commitować.

## Struktura

```
Waffle/                    target aplikacji
├── App/                   punkt wejścia i composition root. Nic od niego nie zależy
├── Views/                 ekrany w SwiftUI i AppKit. Znają tylko Presentation
└── Resources/             katalog ciągów znaków, oryginalne teksty licencji open source
WaffleTests/               testy, które wymagają samej aplikacji
Packages/WaffleKit/        jeden moduł na warstwę (pakiet Swift)
├── Sources/Domain/        reguły i przypadki użycia — obliczenia siatki, rozmieszczenie, ustawienia, lista
│                          układów — oraz porty. Tylko Foundation (i wartości współrzędnych z CoreGraphics)
├── Sources/DataLayer/     implementacje portów — dostępność (AX), ekrany, skróty, ustawienia i sposób ich
│                          zapisu, rzecz otwierana podczas logowania
├── Sources/Presentation/  modele widoku i wartości rysowane przez ekrany. Tylko przypadki użycia, bez frameworka UI
└── Tests/                 testy każdej warstwy, uruchamiane bez aplikacji
```

Zależności biegną wyłącznie z zewnątrz do środka — DataLayer → Domain ← Presentation. Warstwy są
modułami, więc import skierowany w złą stronę się nie skompiluje. Granic, których kompilator nie
widzi (ekrany używają tylko Presentation, Domain tylko Foundation itd.), pilnuje `make check` za
pomocą `scripts/check_layers.py`; reguły są w `scripts/architecture-rules.json`, a rozmieszczenie
warstw tej aplikacji w `architecture.json`. Każde miejsce, w którym aplikacja odstępuje od reguł,
jest opisane wraz z uzasadnieniem w `scripts/architecture-exceptions.json`. Tylko
`App/CompositionRoot.swift` wie, która implementacja stoi za którym portem. Wywołania API
dostępności nigdy nie wychodzą poza `DataLayer`.

Standardem jest zero ostrzeżeń przy ścisłym sprawdzaniu współbieżności w Swift 6. Ostrzeżeń nie
obchodzi się ustawieniami, które je wyłączają.

## Wykorzystywane pakiety

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — skróty globalne
