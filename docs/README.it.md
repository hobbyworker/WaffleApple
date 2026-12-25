<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — il gestore di finestre più semplice e potente</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/it/">Sito web</a> · <a href="https://hobbyworker.me/it/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contatti</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <b>Italiano</b> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle è un’app per la barra dei menu di macOS che dispone le finestre su una griglia. Richiama la
griglia con una scorciatoia, scegli le celle e la finestra attiva ne occupa esattamente l’area. Ogni
disposizione che usi spesso può essere salvata in una scorciatoia dedicata.

![Quattro finestre sistemate con Waffle — tre con il pannello della griglia, la quarta trascinata in un angolo dello schermo](../.github/waffle-macos.gif)

Il codice sorgente di questo repository è rilasciato con licenza MIT. Alcune parti dell’app
distribuita non sono incluse: le icone, un pannello della finestra Impostazioni e gli aggiornamenti.

## Funzioni

- **Pannello della griglia** — scegli da 1 a 12 colonne e righe e fai clic su una cella per
  posizionare la finestra. La griglia riproduce in scala l’area di lavoro di quello schermo, quindi
  le celle che vedi sono esattamente i punti in cui la finestra andrà a posarsi
- **Scorciatoie di disposizione** — salva un nome, un’area della griglia e una combinazione di tasti,
  e la finestra va in quel punto senza che il pannello compaia
- **Passaggio tra gli schermi** — premi di nuovo la stessa scorciatoia di disposizione e la finestra
  passa allo stesso punto dello schermo successivo
- **Angoli** — trascina una finestra in un angolo dello schermo e fermati un attimo: si aprono a
  ventaglio i punti impostati per quell’angolo; rilasciala su uno di essi e la finestra si adatta a
  quell’area
- **Margini** — bordi dello schermo e spazio tra le finestre, attivabili separatamente
- **Tieni aperto il pannello** finché non lo chiudi per sistemare una finestra dopo l’altra; il
  pannello segue la finestra attiva
- **Opacità** — impostata separatamente per la griglia e per ciò che la circonda
- **Esportazione, importazione e ripristino delle impostazioni**, comprese la lista delle
  disposizioni e le scorciatoie
- App della barra dei menu, avvio automatico al login, icona nel Dock facoltativa, modalità chiara
  e scura, 22 lingue

## macOS e Windows

Waffle funziona su macOS e su Windows. Ogni edizione è realizzata a parte per il proprio sistema, con le stesse funzioni.

| Repository | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Download

Scarica il DMG da [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), aprilo e trascina **Waffle.app** nella cartella Applicazioni. Al primo avvio ti guida ad attivare l’autorizzazione Accessibilità (da macOS 27, Controllo del dispositivo e accesso ai dati; dalla versione 27.3, Ignora protezioni di sistema e app). L’app si aggiorna da sola.

## Requisiti

- macOS 14.0 (Sonoma) o successivo, Apple Silicon e Intel
- Serve l’autorizzazione **Accessibilità**; da macOS 27 la stessa autorizzazione si chiama
  **Controllo del dispositivo e accesso ai dati** e, dalla versione 27.3,
  **Ignora protezioni di sistema e app**. macOS permette di spostare e ridimensionare le
  finestre di altre app solo alle app che hanno questa autorizzazione. L’app legge e modifica
  soltanto la posizione e le dimensioni delle finestre

## Compilazione

```sh
make build     # compila con Xcode (gli avvisi sono trattati come errori)
make test      # test dei livelli — Domain, DataLayer, Presentation. L’app non viene avviata
make app-test  # test che richiedono l’app — l’app si apre per un attimo
make check     # ciò che il compilatore non può garantire — confini tra livelli, file di progetto, cataloghi (dopo build)
```

La configurazione di firma e di identità dell’app non è nel repository. Prima di compilare per la
prima volta, copia il file di esempio e inserisci l’ID del tuo team Apple Developer e un tuo
bundle ID. Senza quel file la compilazione si ferma su
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

L’indirizzo del sito e la riga del copyright sono facoltativi. Se li lasci vuoti, mancano i link al
sito e la riga del copyright. Senza immagini per l’icona, l’app usa l’icona generica del sistema e
la barra dei menu un simbolo di sistema.

Se dai un altro nome all’app (`BRAND_NAME`), Xcode, quando apre il progetto, sostituisce con quello
anche il nome dell’app nello schema condiviso (`Waffle.xcodeproj/xcshareddata/xcschemes/`). È il
comportamento previsto, e non serve includere la modifica in un commit.

## Struttura

```
Waffle/                    il target dell’app
├── App/                   punto d’ingresso e radice di composizione. Nulla ne dipende
├── Views/                 schermate SwiftUI e AppKit. Conoscono solo Presentation
└── Resources/             catalogo delle stringhe, testi delle licenze open source
WaffleTests/               test che richiedono l’app stessa
Packages/WaffleKit/        un modulo per livello (un pacchetto Swift)
├── Sources/Domain/        le regole e i casi d’uso — calcoli della griglia, posizionamenti, impostazioni, lista
│                          delle disposizioni — e le porte. Solo Foundation (e le coordinate di CoreGraphics)
├── Sources/DataLayer/     le implementazioni delle porte — Accessibilità (AX), schermi, scorciatoie, impostazioni
│                          e il loro formato di salvataggio, elemento di login
├── Sources/Presentation/  view model e valori che le schermate disegnano. Solo casi d’uso, nessun framework di UI
└── Tests/                 i test di ogni livello, eseguiti senza l’app
```

Le dipendenze vanno solo dall’esterno verso l’interno — DataLayer → Domain ← Presentation. I livelli
sono moduli, quindi un import nel verso sbagliato non compila; i confini che il compilatore non vede
(le schermate usano solo Presentation, Domain usa solo Foundation e così via) li controlla
`make check`, tramite `scripts/check_layers.py`, con le regole in `scripts/architecture-rules.json`
e la posizione dei livelli di questa app in `architecture.json`. Ogni punto in cui l’app si discosta
dalle regole è elencato, con il suo motivo, in `scripts/architecture-exceptions.json`.
`App/CompositionRoot.swift` è l’unico punto che sa quale implementazione sta dietro a ciascuna
porta. Le chiamate all’API di Accessibilità non escono mai da `DataLayer`.

Il criterio è zero avvisi con la concorrenza rigorosa di Swift 6. Gli avvisi non si aggirano con
opzioni che li disattivano.

## Realizzato con

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — scorciatoie globali
