<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — le gestionnaire de fenêtres le plus simple et le plus puissant</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/fr/">Site web</a> · <a href="https://hobbyworker.me/fr/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Contact</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <b>Français</b> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle est une app de barre des menus pour macOS qui organise les fenêtres sur une grille. Affichez
la grille avec un raccourci, choisissez les cellules : la fenêtre active s’ajuste exactement à
la zone choisie. Chaque disposition que vous utilisez souvent peut être enregistrée sous un
raccourci qui lui est propre.

![Quatre fenêtres rangées avec Waffle — trois avec le panneau de grille, la quatrième glissée dans un coin de l’écran](../.github/waffle-macos.gif)

Le code source de ce dépôt est publié sous licence MIT. Certaines parties de l’app distribuée n’y
figurent pas : les icônes, une sous-fenêtre des Réglages et les mises à jour.

## Fonctionnalités

- **Panneau de grille** — choisissez de 1 à 12 colonnes et lignes, puis cliquez sur une cellule pour
  y placer la fenêtre. La grille reproduit à l’échelle la zone de travail de cet écran : les
  cellules que vous voyez sont exactement les emplacements où la fenêtre viendra se poser
- **Raccourcis de disposition** — enregistrez un nom, une zone de la grille et une combinaison de
  touches, et la fenêtre s’y place sans que le panneau apparaisse
- **Passage d’un écran à l’autre** — appuyez de nouveau sur le même raccourci de disposition, et la
  fenêtre passe au même endroit sur l’écran suivant
- **Coins** — faites glisser une fenêtre dans un coin de l’écran et marquez une pause : les
  emplacements définis pour ce coin se déploient en éventail ; relâchez la fenêtre sur l’un
  d’eux, et elle s’ajuste à cette zone
- **Marges** — bords de l’écran et espace entre les fenêtres, activables séparément
- **Gardez le panneau ouvert** jusqu’à ce que vous le fermiez pour ajuster une fenêtre après
  l’autre ; le panneau suit la fenêtre active
- **Opacité** — réglée séparément pour la grille et pour ce qui l’entoure
- **Exporter, importer et réinitialiser les réglages**, liste des dispositions et raccourcis compris
- App de barre des menus, démarrage à l’ouverture de session, icône du Dock facultative, mode clair
  et sombre, 22 langues

## macOS et Windows

Waffle fonctionne sur macOS et sur Windows. Chaque édition est conçue séparément pour son système, avec les mêmes fonctions.

| Dépôt | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Téléchargement

Téléchargez le DMG depuis [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), ouvrez-le et faites glisser **Waffle.app** dans le dossier Applications. Au premier lancement, l’app vous guide pour activer l’autorisation Accessibilité (Contrôle de l’appareil et accès aux données à partir de macOS 27, Ignorer les protections du système et des apps à partir de la version 27.3). L’app se met à jour elle-même.

## Configuration requise

- macOS 14.0 (Sonoma) ou version ultérieure, Apple Silicon et Intel
- L’autorisation **Accessibilité** est nécessaire ; à partir de macOS 27, cette même
  autorisation s’appelle **Contrôle de l’appareil et accès aux données** et, à partir de la
  version 27.3, **Ignorer les protections du système et des apps**. macOS ne permet de
  déplacer et de redimensionner les fenêtres d’autres apps qu’aux apps qui disposent de cette
  autorisation. L’app ne lit et ne modifie que la position et la taille des fenêtres

## Compilation

```sh
make build     # compile avec Xcode (les avertissements sont traités comme des erreurs)
make test      # tests des couches — Domain, DataLayer, Presentation. L’app n’est pas lancée
make app-test  # tests qui ont besoin de l’app — elle se lance brièvement
make check     # ce que le compilateur ne peut pas vérifier — limites des couches, fichier de projet, catalogues (après build)
```

Les paramètres de signature et d’identité de l’app ne sont pas dans le dépôt. Avant la première
compilation, copiez le fichier d’exemple et indiquez-y l’identifiant de votre équipe Apple Developer
ainsi qu’un bundle ID qui vous est propre. Sans ce fichier, la compilation s’arrête sur
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

L’adresse du site et la ligne de copyright sont facultatives. Si vous les laissez vides, les liens
vers le site et la ligne de copyright disparaissent. Sans image pour l’icône, l’app prend l’icône
générique du système, et la barre des menus un symbole du système.

Si vous donnez un autre nom à l’app (`BRAND_NAME`), Xcode, à l’ouverture du projet, remplace aussi
par celui-ci le nom de l’app dans le schéma partagé (`Waffle.xcodeproj/xcshareddata/xcschemes/`).
C’est le comportement attendu, et il est inutile d’inclure cette modification dans un commit.

## Structure

```
Waffle/                    la cible de l’app
├── App/                   point d’entrée et racine de composition. Rien n’en dépend
├── Views/                 écrans SwiftUI et AppKit. Ils ne connaissent que Presentation
└── Resources/             catalogue de chaînes, textes des licences open source
WaffleTests/               tests qui ont besoin de l’app elle-même
Packages/WaffleKit/        un module par couche (un package Swift)
├── Sources/Domain/        règles et cas d’utilisation — calcul de la grille, placements, réglages, liste des
│                          dispositions — et les ports. Foundation uniquement (et les coordonnées de CoreGraphics)
├── Sources/DataLayer/     implémentations des ports — Accessibilité (AX), écrans, raccourcis, réglages et leur
│                          format d’enregistrement, élément d’ouverture
├── Sources/Presentation/  modèles de vue et valeurs que dessinent les écrans. Cas d’utilisation seulement, aucun
│                          framework d’UI
└── Tests/                 les tests de chaque couche, exécutés sans l’app
```

Les dépendances ne vont que de l’extérieur vers l’intérieur — DataLayer → Domain ← Presentation. Les
couches étant des modules, un import dans le mauvais sens ne compile pas ; les limites que le
compilateur ne voit pas (les écrans n’utilisent que Presentation, Domain n’utilise que Foundation,
etc.) sont vérifiées par `make check`, au moyen de `scripts/check_layers.py`, avec les règles dans
`scripts/architecture-rules.json` et l’emplacement des couches de cette app dans `architecture.json`.
Chaque écart de l’app par rapport aux règles est consigné, avec sa raison, dans
`scripts/architecture-exceptions.json`. `App/CompositionRoot.swift` est le seul endroit qui sait
quelle implémentation se trouve derrière quel port. Les appels à l’API Accessibilité ne sortent
jamais de `DataLayer`.

Zéro avertissement avec la concurrence stricte de Swift 6 : c’est la règle. On ne contourne pas
les avertissements par des options qui les désactivent.

## Réalisé avec

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — raccourcis globaux
