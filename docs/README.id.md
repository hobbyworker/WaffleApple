<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — pengelola jendela termudah dan paling ampuh</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/id/">Situs web</a> · <a href="https://hobbyworker.me/id/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">Kontak</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <b>Bahasa Indonesia</b> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle adalah aplikasi bar menu macOS untuk menata jendela dengan kisi. Tampilkan kisi dengan
pintasan, lalu pilih selnya, dan jendela terdepan akan menempati area itu dengan tepat. Tata letak
yang sering dipakai bisa disimpan, masing-masing pada satu pintasan.

![Menata empat jendela dengan Waffle — tiga dengan panel kisi, yang keempat dengan menyeretnya ke sudut layar](../.github/waffle-macos.gif)

Kode sumber di repositori ini berlisensi MIT. Sebagian aplikasi yang didistribusikan — ikon, satu
bagian jendela Pengaturan, dan pembaruan — tidak disertakan di sini.

## Fitur

- **Panel kisi** — atur kolom dan baris dari 1 sampai 12, lalu klik sel untuk menempatkan jendela.
  Kisi adalah gambaran area kerja layar itu yang diperkecil sesuai skala, jadi sel yang terlihat
  adalah tempat jendela akan diletakkan
- **Pintasan tata letak** — simpan nama, area kisi, dan kombinasi tombol, maka jendela langsung
  pindah ke tempat itu tanpa membuka panel
- **Berpindah antarlayar** — tekan lagi pintasan tata letak yang sama, dan jendela pindah ke tempat
  yang sama di monitor berikutnya
- **Sudut** — seret jendela ke sudut layar lalu berhenti sejenak, dan tempat-tempat yang sudah Anda
  atur akan muncul; lepaskan jendela di atas salah satunya, dan jendela akan menempati area itu
- **Margin** — margin di tepi layar dan jarak antarjendela dinyalakan atau dimatikan secara terpisah
- **Biarkan panel tetap terbuka sampai Anda menutupnya**, dan jendela bisa ditata satu per satu
  secara bergantian; panel mengikuti jendela terdepan
- **Opasitas** — kisi dan area di sekitarnya diatur secara terpisah
- **Ekspor, impor, dan atur ulang pengaturan**, termasuk daftar tata letak dan pintasannya
- Aplikasi bar menu, dibuka otomatis saat masuk, ikon Dock opsional, tampilan terang dan
  gelap, 22 bahasa

## macOS dan Windows

Waffle berjalan di macOS dan Windows. Setiap edisi dibuat terpisah untuk sistemnya masing-masing, dengan fitur yang sama.

| Repositori | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## Unduh

Unduh DMG dari [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest), buka, lalu seret **Waffle.app** ke folder Aplikasi. Saat pertama kali dibuka, aplikasi memandu Anda mengaktifkan izin Aksesibilitas (sejak macOS 27 bernama Kontrol Perangkat dan Akses Data, sejak 27.3 bernama Pengabaian Perlindungan Sistem & App). Aplikasi memperbarui dirinya sendiri.

## Persyaratan

- macOS 14.0 (Sonoma) atau lebih baru, Apple Silicon dan Intel
- Izin **Aksesibilitas** diperlukan — sejak macOS 27, izin yang sama bernama
  **Kontrol Perangkat dan Akses Data**, dan sejak 27.3 bernama
  **Pengabaian Perlindungan Sistem & App**. macOS hanya mengizinkan aplikasi yang memiliki izin ini
  untuk memindahkan dan mengubah ukuran jendela aplikasi lain. Aplikasi ini hanya membaca dan
  mengubah posisi serta ukuran jendela

## Membangun

```sh
make build     # build lewat Xcode (peringatan diperlakukan sebagai error)
make test      # tes tiap lapisan — Domain, DataLayer, Presentation. Aplikasi tidak dijalankan
make app-test  # tes yang memerlukan aplikasi — aplikasi terbuka sebentar
make check     # hal yang tidak bisa dijaga kompiler — batas lapisan, file proyek, katalog (setelah build)
```

Pengaturan penandatanganan dan identitas aplikasi tidak ada di repositori. Sebelum build pertama,
salin file contoh lalu isi dengan ID tim Apple Developer dan bundle ID milik Anda sendiri. Tanpa
file itu, build akan berhenti di
`Unable to open base configuration reference file ... Signing.xcconfig`.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Alamat situs dan baris hak cipta boleh dikosongkan. Jika dikosongkan, tautan ke situs dan baris hak
cipta tidak ditampilkan. Tanpa gambar ikon, aplikasi memakai ikon bawaan sistem, dan bar menu
memakai simbol sistem.

Jika Anda mengganti nama aplikasi (`BRAND_NAME`), Xcode juga mengubah nama aplikasi di dalam skema
bersama (`Waffle.xcodeproj/xcshareddata/xcschemes/`) saat membuka proyek. Ini memang perilaku yang
diharapkan, dan perubahan itu tidak perlu di-commit.

## Struktur

```
Waffle/                    target aplikasi
├── App/                   titik masuk dan composition root. Tidak ada yang bergantung padanya
├── Views/                 layar SwiftUI dan AppKit. Hanya mengenal Presentation
└── Resources/             katalog string, teks asli lisensi sumber terbuka
WaffleTests/               tes yang memerlukan aplikasi itu sendiri
Packages/WaffleKit/        satu modul untuk tiap lapisan (paket Swift)
├── Sources/Domain/        aturan dan use case — perhitungan kisi, penempatan, pengaturan, daftar tata letak —
│                          serta port. Hanya memakai Foundation (dan nilai koordinat CoreGraphics)
├── Sources/DataLayer/     implementasi port — Aksesibilitas (AX), layar, pintasan, pengaturan beserta format
│                          penyimpanannya, item masuk
├── Sources/Presentation/  view model dan nilai yang digambar oleh layar.
│                          Hanya memanggil use case, tidak mengenal framework UI
└── Tests/                 tes tiap lapisan — berjalan tanpa aplikasi
```

Dependensi hanya mengalir dari luar ke dalam — DataLayer → Domain ← Presentation. Karena tiap
lapisan adalah modul tersendiri, import yang mengarah terbalik tidak akan terkompilasi. Batas yang
tidak terlihat oleh kompiler (layar hanya memakai Presentation, Domain hanya memakai Foundation, dan
sebagainya) diperiksa oleh `make check` — pemeriksanya adalah `scripts/check_layers.py` (aturannya
di `scripts/architecture-rules.json`, letak lapisan aplikasi ini di `architecture.json`). Setiap
bagian yang menyimpang dari aturan dicatat satu per satu beserta alasannya di
`scripts/architecture-exceptions.json`. Hanya satu tempat yang tahu implementasi mana berdiri di
balik port mana, yaitu `App/CompositionRoot.swift`. Panggilan API Aksesibilitas tidak pernah keluar
dari `DataLayer`.

Standarnya adalah nol peringatan dalam mode konkurensi ketat Swift 6. Peringatan tidak disiasati
dengan pengaturan yang mematikannya.

## Dibangun dengan

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — pintasan global
