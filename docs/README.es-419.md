<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — el administrador de ventanas más fácil y potente</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/es-419/">Sitio web</a> · <a href="https://hobbyworker.me/es-419/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contacto</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <b>Español (Latinoamérica)</b> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle es una app de barra de menús para macOS que organiza las ventanas en una cuadrícula. Abre la
cuadrícula con un atajo, elige las celdas y la ventana activa ocupa exactamente esa área. Las
disposiciones que usas con frecuencia se pueden guardar, cada una, en su propio atajo.

![Cuatro ventanas organizadas con Waffle: tres con el panel de la cuadrícula y la cuarta, arrastrada a una esquina de la pantalla](../.github/waffle-macos.gif)

El código fuente de este repositorio tiene licencia MIT. Algunas partes de la app que se distribuye
no están aquí: los íconos, uno de los paneles de la ventana de Configuración y las actualizaciones.

## Funciones

- **Panel de la cuadrícula** — elige de 1 a 12 columnas y filas y haz clic en una celda para colocar
  la ventana. La cuadrícula es el área de trabajo de esa pantalla dibujada a escala, así que las
  celdas que ves son exactamente los lugares donde va a quedar la ventana
- **Atajos de disposición** — guarda un nombre, un área de la cuadrícula y una combinación de
  teclas, y la ventana va a ese lugar sin que aparezca el panel
- **Cambio entre pantallas** — vuelve a presionar el mismo atajo de disposición y la ventana pasa al
  mismo lugar del monitor siguiente
- **Esquinas** — arrastra una ventana a una esquina de la pantalla y detente un momento: se
  despliegan los lugares que definiste para esa esquina; suelta la ventana sobre uno y ocupará esa
  área
- **Márgenes** — bordes de la pantalla y espacio entre ventanas, que se activan y desactivan por
  separado
- **Deja el panel abierto** hasta que lo cierres y podrás acomodar una ventana tras otra; el panel
  sigue a la ventana activa
- **Opacidad** — se ajusta por separado para la cuadrícula y para lo que la rodea
- **Exportar, importar y restablecer la configuración**, con la lista de disposiciones y los atajos
  incluidos
- App de barra de menús, apertura automática al iniciar sesión, ícono del Dock opcional, modo claro
  y oscuro, 22 idiomas

## macOS y Windows

Waffle funciona en macOS y en Windows. Cada edición se hizo por separado para su sistema, con las mismas funciones.

| Repositorio | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Descargar

Descarga el DMG desde [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), ábrelo y arrastra **Waffle.app** a la carpeta Aplicaciones. Al abrirlo por primera vez, te indica cómo activar el permiso de Accesibilidad (Control de dispositivos y acceso a los datos a partir de macOS 27; Anular protección del sistema y de las apps a partir de la 27.3). La app se actualiza sola.

## Requisitos

- macOS 14.0 (Sonoma) o posterior, Apple Silicon e Intel
- Se necesita el permiso de **Accesibilidad**; a partir de macOS 27, ese mismo permiso se llama
  **Control de dispositivos y acceso a los datos** y, a partir de la 27.3,
  **Anular protección del sistema y de las apps**. macOS solo permite mover y cambiar el tamaño de
  las ventanas de otras apps a las apps que tienen ese permiso. La app solo lee y cambia la posición
  y el tamaño de las ventanas

## Compilación

```sh
make build     # compila con Xcode (las advertencias se tratan como errores)
make test      # pruebas de las capas — Domain, DataLayer, Presentation. No abre la app
make app-test  # pruebas que necesitan la app — la app se abre un momento
make check     # lo que el compilador no garantiza — límites entre capas, archivo del proyecto, catálogos (después de build)
```

La configuración de firma y de identidad de la app no está en el repositorio. Antes de compilar por
primera vez, copia el archivo de ejemplo e ingresa el ID de tu equipo de Apple Developer y un
bundle ID propio. Sin ese archivo, la compilación se detiene en
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

La dirección del sitio web y la línea de copyright son opcionales. Si las dejas vacías, desaparecen
los enlaces al sitio y la línea de copyright. Sin imágenes para el ícono, la app usa el ícono
genérico del sistema, y la barra de menús, un símbolo del sistema.

Si le das otro nombre a la app (`BRAND_NAME`), Xcode, al abrir el proyecto, también reemplaza el
nombre de la app en el esquema compartido (`Waffle.xcodeproj/xcshareddata/xcschemes/`) por el
nuevo. Es lo esperado, y no es necesario hacer commit de ese cambio.

## Estructura

```
Waffle/                    el target de la app
├── App/                   punto de entrada y raíz de composición. Nada depende de esto
├── Views/                 pantallas en SwiftUI y AppKit. Solo conocen Presentation
└── Resources/             catálogo de cadenas, textos de las licencias de código abierto
WaffleTests/               pruebas que necesitan la propia app
Packages/WaffleKit/        un módulo por capa (un paquete Swift)
├── Sources/Domain/        las reglas y los casos de uso — cálculos de la cuadrícula, colocación, configuración,
│                          lista de disposiciones — y los puertos. Solo Foundation (y las coordenadas de CoreGraphics)
├── Sources/DataLayer/     las implementaciones de los puertos — Accesibilidad (AX), pantallas, atajos,
│                          configuración y su formato de almacenamiento, ítem de inicio
├── Sources/Presentation/  modelos de vista y los valores que dibujan las pantallas. Solo casos de uso, ningún
│                          framework de UI
└── Tests/                 las pruebas de cada capa, que se ejecutan sin la app
```

Las dependencias solo van de afuera hacia adentro: DataLayer → Domain ← Presentation. Como las capas
son módulos, un import en sentido contrario no compila; los límites que el compilador no ve (las
pantallas solo usan Presentation, Domain solo usa Foundation, etc.) los vigila `make check` mediante
`scripts/check_layers.py`, con las reglas en `scripts/architecture-rules.json` y el lugar de cada
capa de esta app en `architecture.json`. Cada punto en el que la app se aparta de las reglas figura,
con su motivo, en `scripts/architecture-exceptions.json`. `App/CompositionRoot.swift` es el único
lugar que sabe qué implementación hay detrás de cada puerto. Las llamadas a la API de Accesibilidad
nunca salen de `DataLayer`.

El criterio es cero advertencias con la concurrencia estricta de Swift 6. Las advertencias no se
evitan con opciones que las desactiven.

## Hecho con

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — atajos globales
