<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — en kolay, en güçlü pencere yöneticisi</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/tr/">Web sitesi</a> · <a href="https://hobbyworker.me/en/projects/waffle/">Blog</a> · <a href="mailto:support@hobbyworker.me">İletişim</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <b>Türkçe</b> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle, pencereleri ızgara üzerinde düzenleyen bir macOS menü çubuğu uygulamasıdır. Bir kısayolla
ızgarayı açıp hücreleri seçtiğinizde öndeki pencere tam olarak o alana yerleşir; sık kullandığınız
yerleşimleri de birer kısayola kaydedebilirsiniz.

![Waffle ile dört pencereyi düzenleme — üçü ızgara paneliyle, dördüncüsü ekranın köşesine sürüklenerek](../.github/waffle-macos.gif)

Bu depodaki kaynak kodu MIT lisanslıdır. Dağıtılan uygulamanın bazı parçaları — simgeleri, Ayarlar
penceresinin bir bölmesi ve güncellemeleri — burada yer almaz.

## Özellikler

- **Izgara paneli** — sütun ve satır sayısını 1 ile 12 arasında belirleyin, pencereyi yerleştirmek
  için bir hücreye tıklayın. Izgara, o ekranın çalışma alanının aynı oranlarla küçültülmüş hâlidir;
  bu yüzden gördüğünüz hücreler, pencerenin yerleşeceği yerlerin ta kendisidir
- **Yerleşim kısayolları** — bir ad, bir ızgara alanı ve bir tuş kombinasyonu kaydedin; pencere,
  panel açılmadan doğrudan o yere gider
- **Ekranlar arası geçiş** — aynı yerleşim kısayoluna yeniden bastığınızda pencere, sonraki
  monitörde aynı yere geçer
- **Köşeler** — bir pencereyi ekranın köşesine sürükleyip kısa bir süre bekleyin; önceden
  belirlediğiniz yerler açılır. Pencereyi bunlardan birinin üzerine bırakırsanız pencere o alana
  oturur
- **Boşluklar** — ekran kenarlarındaki boşluk ile pencereler arasındaki boşluk ayrı ayrı açılıp
  kapatılır
- **Paneli kapatana kadar açık tutarsanız** pencereleri sırayla tek tek yerleştirebilirsiniz; panel
  öndeki pencereyi izler
- **Opaklık** — ızgara ve çevresindeki alan için ayrı ayrı ayarlanır
- **Ayarları dışa aktarma, içe aktarma ve sıfırlama**, yerleşim listesi ve kısayollar dahil
- Menü çubuğu uygulaması, oturum açıldığında otomatik başlatma, isteğe bağlı Dock simgesi, açık ve
  koyu görünüş, 22 dil

## macOS ve Windows

Waffle, macOS ve Windows’ta çalışır. Her sürüm, aynı özelliklerle kendi sistemi için ayrı olarak geliştirildi.

| Depo | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## İndir

DMG dosyasını [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) sayfasından indirip açın ve **Waffle.app** uygulamasını Uygulamalar klasörüne sürükleyin. İlk açılışta uygulama, Erişilebilirlik iznini (macOS 27’den itibaren Aygıt Denetimi ve Veri Erişimi, 27.3’ten itibaren Sistem ve Uygulama Korumasını Geçersiz Kılma) açmanız için size yol gösterir. Uygulama kendi kendini günceller.

## Gereksinimler

- macOS 14.0 (Sonoma) veya üzeri, Apple Silicon ve Intel
- **Erişilebilirlik** izni gerekir; aynı izin macOS 27’den itibaren
  **Aygıt Denetimi ve Veri Erişimi**, 27.3’ten itibaren
  **Sistem ve Uygulama Korumasını Geçersiz Kılma** adını taşır. macOS, başka uygulamaların pencerelerini taşıma ve
  yeniden boyutlandırma olanağını yalnızca bu izne sahip uygulamalara tanır. Uygulama, pencerelerin
  yalnızca konumunu ve boyutunu okur ve değiştirir

## Derleme

```sh
make build     # Xcode ile derleme (uyarılar hata sayılır)
make test      # katmanların testleri — Domain, DataLayer, Presentation. Uygulama açılmaz
make app-test  # uygulamanın kendisini gerektiren testler — uygulama kısa bir süre açılır
make check     # derleyicinin denetleyemediği şeyler — katman sınırları, proje dosyası, kataloglar (build’den sonra)
```

İmzalama ve uygulama kimliği ayarları depoda yer almaz. İlk derlemeden önce örnek dosyayı kopyalayıp
kendi Apple Developer ekip kimliğinizi (Team ID) ve bundle ID’nizi yazın. Bu dosya olmadan derleme
`Unable to open base configuration reference file ... Signing.xcconfig` hatasıyla durur.

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

Site adresi ve telif hakkı satırı isteğe bağlıdır. Boş bırakırsanız site bağlantıları ve telif hakkı
satırı yer almaz. Simge görselleri yoksa uygulama sistemin varsayılan simgesini, menü çubuğu da bir
sistem sembolünü kullanır.

Uygulamanın adını (`BRAND_NAME`) değiştirirseniz Xcode, projeyi açtığında paylaşılan şemadaki
(`Waffle.xcodeproj/xcshareddata/xcschemes/`) uygulama adını da buna göre değiştirir. Bu beklenen bir
durumdur; commit etmenize gerek yoktur.

## Yapı

```
Waffle/                    uygulama hedefi (target)
├── App/                   giriş noktası ve composition root. Hiçbir şey ona bağımlı değildir
├── Views/                 SwiftUI ve AppKit ekranları. Yalnızca Presentation katmanını bilir
└── Resources/             dize kataloğu, açık kaynak lisanslarının özgün metinleri
WaffleTests/               uygulamanın kendisini gerektiren testler
Packages/WaffleKit/        her katman için bir modül (Swift paketi)
├── Sources/Domain/        kurallar ve kullanım senaryoları — ızgara hesapları, yerleştirme, ayarlar, yerleşim listesi —
│                          ve portlar. Yalnızca Foundation’ı (ve CoreGraphics’in koordinat değerlerini) kullanır
├── Sources/DataLayer/     portların implementasyonları — Erişilebilirlik (AX), ekranlar, kısayollar, ayarlar ve
│                          saklanma biçimleri, oturum açma öğesi
├── Sources/Presentation/  görünüm modelleri ve ekranların çizdiği değerler.
│                          Yalnızca kullanım senaryolarını çağırır, hiçbir UI framework’ünü bilmez
└── Tests/                 her katmanın testleri — uygulama olmadan çalışır
```

Bağımlılıklar yalnızca dışarıdan içeriye doğru akar — DataLayer → Domain ← Presentation. Katmanlar
ayrı modüller olduğu için ters yöne giden bir import derlenmez. Derleyicinin göremediği sınırları
(ekranların yalnızca Presentation’ı, Domain’in yalnızca Foundation’ı kullanması gibi) `make check`
denetler; bu denetimi `scripts/check_layers.py` betiği yapar (kurallar
`scripts/architecture-rules.json` dosyasında, bu uygulamanın katmanlarının yerleri
`architecture.json` dosyasındadır). Kurallardan sapılan her yer, gerekçesiyle birlikte
`scripts/architecture-exceptions.json` dosyasında tek tek listelenir. Hangi implementasyonun hangi
portun arkasında durduğunu yalnızca tek bir yer bilir: `App/CompositionRoot.swift`. Erişilebilirlik
API’sine yapılan çağrılar `DataLayer` dışına çıkmaz.

Ölçüt, Swift 6’nın katı eşzamanlılık modunda sıfır uyarıdır. Uyarılar, onları kapatan ayarlarla
geçiştirilmez.

## Kullanılan kitaplıklar

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — global kısayollar
