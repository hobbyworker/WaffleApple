<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — o gestor de janelas mais fácil e potente</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/pt/">Site</a> · <a href="https://hobbyworker.me/pt/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contacto</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <b>Português (Portugal)</b> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

O Waffle é uma app da barra de menus do macOS que arruma as janelas numa grelha. Abra a grelha com
um atalho, escolha as células e a janela da frente ajusta-se exatamente a essa área; as disposições
que usa muitas vezes podem ficar guardadas, cada uma, num atalho.

![Quatro janelas arrumadas com o Waffle — três com o painel da grelha, a quarta arrastada até um canto do ecrã](../.github/waffle-macos.gif)

O código-fonte deste repositório está sob a licença MIT. Algumas partes da app distribuída — os
ícones, um dos painéis da janela de definições e as atualizações — não estão aqui.

## Funcionalidades

- **Painel da grelha** — defina de 1 a 12 colunas e linhas e clique numa célula para colocar a
  janela. A grelha é a área de trabalho desse ecrã desenhada à escala, por isso as células que vê
  são exatamente os sítios onde a janela vai ficar
- **Atalhos de disposição** — guarde um nome, uma área da grelha e uma combinação de teclas, e a
  janela vai para esse sítio sem que o painel apareça
- **Ciclo entre ecrãs** — prima de novo o mesmo atalho de disposição e a janela passa para o mesmo
  sítio do monitor seguinte
- **Canto** — arraste uma janela até um canto do ecrã e pare um instante: aparecem os lugares que
  definiu para esse canto; largue a janela sobre um deles e ela ajusta-se a essa área
- **Margens** — os limites do ecrã e o espaço entre janelas, ativados e desativados em separado
- **Mantenha o painel aberto até o fechar** e ajuste uma janela atrás da outra; o painel segue a
  janela da frente
- **Opacidade** — definida em separado para a grelha e para o que está à volta dela
- **Exportar, importar e repor as definições**, incluindo a lista de disposições e os atalhos
- App da barra de menus, abertura ao iniciar sessão, ícone na Dock opcional, claro e escuro,
  22 idiomas

## macOS e Windows

O Waffle funciona no macOS e no Windows. As mesmas funcionalidades foram feitas em separado para cada sistema operativo.

| Repositório | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Transferir

Transfira o DMG em [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), abra-o e arraste o **Waffle.app** para a pasta Aplicações. Na primeira abertura, a app explica como ativar a permissão de Acessibilidade (Controlo do dispositivo e acesso a dados a partir do macOS 27; Anulação das proteções do sistema e das aplicações a partir do 27.3). A app atualiza-se sozinha.

## Requisitos

- macOS 14.0 (Sonoma) ou posterior, Apple Silicon e Intel
- É necessária a permissão de **Acessibilidade**; a partir do macOS 27, a mesma permissão chama-se
  **Controlo do dispositivo e acesso a dados** e, a partir do 27.3,
  **Anulação das proteções do sistema e das aplicações**. O macOS só permite mover e redimensionar as janelas
  de outras apps às apps que têm essa permissão. A app apenas lê e altera a posição e o tamanho das
  janelas

## Compilação

```sh
make build     # compila com o Xcode (os avisos são tratados como erros)
make test      # testes das camadas — Domain, DataLayer, Presentation. Não abre a app
make app-test  # testes que precisam da app — a app abre por um instante
make check     # o que o compilador não garante — limites entre camadas, ficheiro do projeto, catálogos (depois do build)
```

As definições de assinatura e de identidade da app não estão no repositório. Antes de compilar pela
primeira vez, copie o ficheiro de exemplo e indique o ID da sua equipa do Apple Developer e um
bundle ID seu. Sem esse ficheiro, a compilação para em
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

O endereço do site e a linha de direitos de autor são opcionais. Se ficarem vazios, a app fica sem
as ligações para o site e sem a linha de direitos de autor. Sem as imagens do ícone, a app usa o
ícone genérico do sistema e, na barra de menus, um símbolo do sistema.

Se mudar o nome da app (`BRAND_NAME`), o Xcode, ao abrir o projeto, também passa esse nome para o
esquema partilhado (`Waffle.xcodeproj/xcshareddata/xcschemes/`). É o esperado, e não é preciso
fazer commit dessa alteração.

## Estrutura

```
Waffle/                    o target da app
├── App/                   ponto de entrada e raiz de composição. Nada depende dele
├── Views/                 os ecrãs em SwiftUI e AppKit. Só conhecem Presentation
└── Resources/             catálogo de strings, textos originais das licenças de código aberto
WaffleTests/               testes que precisam da própria app
Packages/WaffleKit/        um módulo por camada (um pacote Swift)
├── Sources/Domain/        as regras e os casos de uso — cálculos da grelha, colocação, definições, lista de
│                          disposições — e as portas. Só Foundation (e as coordenadas do CoreGraphics)
├── Sources/DataLayer/     as implementações das portas — Acessibilidade (AX), ecrãs, atalhos, definições e o
│                          formato em que são guardadas, item de início de sessão
├── Sources/Presentation/  view models e os valores que os ecrãs desenham. Só casos de uso, nenhuma framework
│                          de interface
└── Tests/                 os testes de cada camada, executados sem a app
```

As dependências só vão de fora para dentro — DataLayer → Domain ← Presentation. Como as camadas são
módulos, um import no sentido contrário não compila; os limites que o compilador não vê (os ecrãs
só usam Presentation, o Domain só usa Foundation, etc.) são verificados pelo `make check`, através
do `scripts/check_layers.py` — as regras estão em `scripts/architecture-rules.json` e o lugar de cada
camada desta app em `architecture.json` —, e cada ponto em que a app se afasta das regras está
registado, com o motivo, em `scripts/architecture-exceptions.json`. O único sítio que sabe que
implementação está por trás de cada porta é `App/CompositionRoot.swift`. As chamadas à API de
Acessibilidade nunca saem de `DataLayer`.

A norma é zero avisos com a concorrência estrita do Swift 6. Os avisos não são contornados com
definições que os desligam.

## Utiliza

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — atalhos globais
