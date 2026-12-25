<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — самый простой и мощный менеджер окон</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/ru/">Сайт</a> · <a href="https://hobbyworker.me/ru/projects/waffle/">Блог</a> · <a href="mailto:support@hobbyworker.me">Связаться</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <b>Русский</b> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle — приложение для строки меню macOS, которое расставляет окна по сетке. Вызовите сетку
сочетанием клавиш и выберите ячейки — активное окно точно займёт эту область. Часто используемые
макеты можно сохранить, закрепив за каждым своё сочетание клавиш.

![Waffle расставляет четыре окна — три с помощью панели сетки, четвёртое перетаскиванием в угол экрана](../.github/waffle-macos.gif)

Исходный код в этом репозитории доступен по лицензии MIT. Некоторых частей выпускаемого приложения
здесь нет — значков, одного раздела окна настроек и обновлений.

## Возможности

- **Панель сетки** — от 1 до 12 столбцов и строк; щёлкните ячейку, чтобы поставить туда окно.
  Сетка — это рабочая область этого экрана в уменьшенном масштабе, поэтому ячейки, которые вы
  видите, и есть те места, куда встанет окно
- **Сочетания для макетов** — сохраните название, область на сетке и сочетание клавиш, и окно будет
  вставать на это место без панели
- **Переход между экранами** — нажмите то же сочетание для макета ещё раз, и окно перейдёт на то же
  место следующего монитора
- **Углы** — перетащите окно в угол экрана и ненадолго задержите его там: раскроются заданные вами
  места; отпустите окно над одним из них, и оно займёт эту область
- **Отступы** — от краёв экрана и между окнами, включаются по отдельности
- **Оставьте панель открытой**, пока сами её не закроете, и размещайте окна одно за другим; панель
  следует за активным окном
- **Непрозрачность** — отдельно для сетки и для всего, что вокруг неё
- **Экспорт, импорт и сброс настроек**, включая макеты и их сочетания клавиш
- Приложение в строке меню, автозапуск при входе в систему, значок в Dock по желанию, светлое и
  тёмное оформление, 22 языка

## macOS и Windows

Waffle работает в macOS и Windows. Каждая версия сделана отдельно под свою систему, с теми же возможностями.

| Репозиторий | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Загрузка

Скачайте DMG со страницы [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), откройте его и перетащите **Waffle.app** в папку «Программы». При первом запуске программа подскажет, как включить разрешение «Универсальный доступ» (начиная с macOS 27 — «Управление устройством и доступ к данным», начиная с 27.3 — «Обход защиты системы и приложений»). Обновляется программа сама.

## Требования

- macOS 14.0 (Sonoma) или новее, Apple Silicon и Intel
- Нужно разрешение «**Универсальный доступ**»; начиная с macOS 27 это же разрешение называется
  «**Управление устройством и доступ к данным**», а начиная с 27.3 —
  «**Обход защиты системы и приложений**». macOS позволяет перемещать окна других приложений
  и менять их размер только приложениям с этим разрешением. Приложение читает и меняет только
  положение и размер окон

## Сборка

```sh
make build     # сборка через Xcode (предупреждения считаются ошибками)
make test      # тесты слоёв — Domain, DataLayer, Presentation. Приложение не запускается
make app-test  # тесты, которым нужно приложение, — оно ненадолго запускается
make check     # то, что не может удержать компилятор, — границы слоёв, файл проекта, каталоги (после build)
```

Настроек подписи и идентификационных данных приложения в репозитории нет. Перед первой сборкой
скопируйте файл-пример и укажите в нём свой Team ID из Apple Developer и собственный bundle ID. Без
этого файла сборка останавливается на
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Адрес сайта и строка об авторских правах необязательны. Если оставить их пустыми, ссылок на сайт и
строки об авторских правах не будет. Без изображения значка приложение получает стандартный значок
системы, а строка меню — системный символ.

Если дать приложению другое название (`BRAND_NAME`), Xcode при открытии проекта заменит на него и
название приложения в общей схеме (`Waffle.xcodeproj/xcshareddata/xcschemes/`). Это ожидаемо, и
коммитить это изменение не нужно.

## Структура

```
Waffle/                    таргет приложения
├── App/                   точка входа и корень композиции. От него ничего не зависит
├── Views/                 экраны на SwiftUI и AppKit. Знают только Presentation
└── Resources/             каталог строк, оригинальные тексты лицензий открытого ПО
WaffleTests/               тесты, которым нужно само приложение
Packages/WaffleKit/        по модулю на слой (пакет Swift)
├── Sources/Domain/        правила и сценарии использования — расчёт сетки, размещение, настройки, список
│                          макетов — и порты. Только Foundation (и значения координат из CoreGraphics)
├── Sources/DataLayer/     реализации портов — универсальный доступ (AX), экраны, сочетания клавиш, настройки
│                          и формат их хранения, объект входа
├── Sources/Presentation/  модели представления и значения, отображаемые экранами. Только сценарии использования,
│                          без UI-фреймворка
└── Tests/                 тесты каждого слоя, работают без приложения
```

Зависимости направлены только снаружи внутрь — DataLayer → Domain ← Presentation. Слои — это модули,
поэтому импорт в обратную сторону не компилируется. Границы, которых компилятор не видит (экраны
используют только Presentation, Domain — только Foundation и т. д.), проверяет `make check` с
помощью `scripts/check_layers.py`; правила лежат в `scripts/architecture-rules.json`, а расположение
слоёв этого приложения — в `architecture.json`. Каждое место, где приложение отступает от правил,
записано вместе с причиной в `scripts/architecture-exceptions.json`. Какая реализация стоит за каким
портом, знает только `App/CompositionRoot.swift`. Вызовы API универсального доступа не выходят за
пределы `DataLayer`.

Стандарт — ноль предупреждений при строгой проверке параллелизма Swift 6. Предупреждения не обходят
настройками, которые их отключают.

## Используемые пакеты

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — глобальные сочетания клавиш
