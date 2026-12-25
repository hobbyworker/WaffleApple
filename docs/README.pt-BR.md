<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — o gerenciador de janelas mais fácil e poderoso</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/pt-br/">Site</a> · <a href="https://hobbyworker.me/pt-br/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contato</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <b>Português (Brasil)</b> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

O Waffle é um app de barra de menus para macOS que organiza as janelas em uma grade. Abra a grade
com um atalho, escolha as células e a janela ativa se encaixa exatamente nessa área. Os layouts que
você usa com frequência podem ficar guardados, cada um, em um atalho próprio.

![Quatro janelas organizadas com o Waffle — três com o painel da grade, a quarta arrastada até um canto da tela](../.github/waffle-macos.gif)

O código-fonte deste repositório está sob a licença MIT. Algumas partes do app distribuído não estão
aqui: os ícones, um dos painéis da janela de Ajustes e as atualizações.

## Recursos

- **Painel da grade** — escolha de 1 a 12 colunas e linhas e clique em uma célula para posicionar a
  janela. A grade é a área de trabalho daquela tela desenhada em escala, então as células que você
  vê são exatamente os lugares onde a janela vai ficar
- **Atalhos de layout** — salve um nome, uma área da grade e uma combinação de teclas, e a janela vai
  para esse lugar sem que o painel apareça
- **Alternância entre telas** — pressione o mesmo atalho de layout de novo e a janela passa para o
  mesmo lugar no monitor seguinte
- **Cantos** — arraste uma janela até um canto da tela e pare por um instante: os lugares que você
  definiu para aquele canto se abrem em leque; solte a janela sobre um deles e ela preenche essa área
- **Margens** — bordas da tela e espaço entre as janelas, ativados e desativados separadamente
- **Mantenha o painel aberto** até fechá-lo para encaixar uma janela depois da outra; o painel
  acompanha a janela ativa
- **Opacidade** — definida separadamente para a grade e para o que fica ao redor dela
- **Exportar, importar e redefinir os ajustes**, incluindo a lista de layouts e os atalhos
- App da barra de menus, abertura automática no início da sessão, ícone no Dock opcional, modo claro
  e escuro, 22 idiomas

## macOS e Windows

O Waffle funciona no macOS e no Windows. Cada edição foi feita separadamente para o seu sistema, com os mesmos recursos.

| Repositório | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Download

Baixe o DMG em [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), abra-o e arraste o **Waffle.app** para a pasta Aplicativos. Na primeira abertura, o app mostra como ativar a permissão de Acessibilidade (Controle do Dispositivo e Acesso a Dados a partir do macOS 27; Ignorar Proteção do Sistema e dos Apps a partir do 27.3). O app se atualiza sozinho.

## Requisitos

- macOS 14.0 (Sonoma) ou posterior, Apple Silicon e Intel
- É necessária a permissão de **Acessibilidade**; a partir do macOS 27, a mesma permissão se chama
  **Controle do Dispositivo e Acesso a Dados** e, a partir do 27.3,
  **Ignorar Proteção do Sistema e dos Apps**. O macOS só permite mover e redimensionar janelas de
  outros apps aos apps que têm essa permissão. O app apenas lê e altera a posição e o tamanho das
  janelas

## Compilação

```sh
make build     # compila pelo Xcode (avisos são tratados como erros)
make test      # testes das camadas — Domain, DataLayer, Presentation. Não abre o app
make app-test  # testes que precisam do app — o app abre por um instante
make check     # o que o compilador não garante — limites entre camadas, arquivo do projeto, catálogos (depois do build)
```

As configurações de assinatura e de identidade do app não estão no repositório. Antes de compilar
pela primeira vez, copie o arquivo de exemplo e preencha o ID da sua equipe do Apple Developer e um
bundle ID próprio. Sem esse arquivo, a compilação é interrompida em
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

O endereço do site e a linha de copyright são opcionais. Se ficarem vazios, o app fica sem os links
para o site e sem a linha de copyright. Sem as imagens do ícone, o app usa o ícone genérico do
sistema, e a barra de menus, um símbolo do sistema.

Se você der outro nome ao app (`BRAND_NAME`), o Xcode, ao abrir o projeto, também troca o nome do
app no esquema compartilhado (`Waffle.xcodeproj/xcshareddata/xcschemes/`) pelo novo. Isso é
esperado, e não é preciso fazer commit dessa mudança.

## Estrutura

```
Waffle/                    o target do app
├── App/                   ponto de entrada e raiz de composição. Nada depende dele
├── Views/                 telas em SwiftUI e AppKit. Só conhecem Presentation
└── Resources/             catálogo de strings, textos das licenças de código aberto
WaffleTests/               testes que precisam do próprio app
Packages/WaffleKit/        um módulo por camada (um pacote Swift)
├── Sources/Domain/        as regras e os casos de uso — cálculos da grade, posicionamento, ajustes, lista de
│                          layouts — e as portas. Só Foundation (e as coordenadas do CoreGraphics)
├── Sources/DataLayer/     as implementações das portas — Acessibilidade (AX), telas, atalhos, ajustes e o
│                          formato em que são guardados, item de início
├── Sources/Presentation/  view models e os valores que as telas desenham. Só casos de uso, nenhum framework
│                          de UI
└── Tests/                 os testes de cada camada, executados sem o app
```

As dependências só vão de fora para dentro — DataLayer → Domain ← Presentation. Como as camadas são
módulos, um import no sentido contrário não compila; os limites que o compilador não enxerga (as
telas só usam Presentation, Domain só usa Foundation etc.) ficam a cargo do `make check`, por meio
do `scripts/check_layers.py`, com as regras em `scripts/architecture-rules.json` e o lugar de cada
camada deste app em `architecture.json`. Cada ponto em que o app foge das regras está listado, com o
motivo, em `scripts/architecture-exceptions.json`. O único lugar que sabe qual implementação fica
por trás de cada porta é `App/CompositionRoot.swift`. As chamadas à API de Acessibilidade nunca saem
de `DataLayer`.

O padrão é zero avisos com a concorrência estrita do Swift 6. Avisos não são contornados com
configurações que os desligam.

## Feito com

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — atalhos globais
