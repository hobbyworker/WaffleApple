<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — सबसे आसान और दमदार विंडो मैनेजर</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/hi/">वेबसाइट</a> · <a href="https://hobbyworker.me/en/projects/waffle/">ब्लॉग</a> · <a href="mailto:support@hobbyworker.me">संपर्क</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <b>हिन्दी</b> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle एक macOS मेनू बार ऐप है, जो विंडो को ग्रिड पर व्यवस्थित करता है। शॉर्टकट से ग्रिड खोलें और सेल चुनें — सबसे आगे
वाली विंडो ठीक उसी हिस्से में फ़िट हो जाएगी। जिन लेआउट का आप अक्सर इस्तेमाल करते हैं, उन्हें एक-एक शॉर्टकट पर सेव करके
रख सकते हैं।

![Waffle से चार विंडो व्यवस्थित करना — तीन ग्रिड पैनल से, चौथी स्क्रीन के कोने तक ड्रैग करके](../.github/waffle-macos.gif)

इस रिपॉज़िटरी का सोर्स कोड MIT लाइसेंस के तहत है। डिस्ट्रिब्यूट होने वाले ऐप की कुछ चीज़ें — आइकॉन, सेटिंग विंडो का एक
हिस्सा और अपडेट — इसमें शामिल नहीं हैं।

## सुविधाएँ

- **ग्रिड पैनल** — कॉलम और पंक्तियाँ 1 से 12 तक तय करें, और किसी सेल पर क्लिक करके विंडो रखें। ग्रिड उस स्क्रीन के वर्क
  एरिया का उसी अनुपात में छोटा किया गया रूप है, इसलिए जो सेल आपको दिखते हैं, विंडो ठीक वहीं जाती है
- **लेआउट शॉर्टकट** — नाम, ग्रिड का क्षेत्र और की-कॉम्बिनेशन सेव कर दें, फिर पैनल खोले बिना ही विंडो उस जगह पहुँच
  जाती है
- **स्क्रीन बदलना** — वही लेआउट शॉर्टकट दोबारा दबाएँ, तो विंडो अगले मॉनिटर पर उसी जगह चली जाती है
- **कोने** — किसी विंडो को स्क्रीन के कोने में ड्रैग करें और थोड़ा रुकें, तो पहले से तय की गई जगहें खुल जाती हैं; विंडो को
  उनमें से किसी एक पर छोड़ें, तो वह उसी क्षेत्र में फ़िट हो जाती है
- **मार्जिन** — स्क्रीन के किनारों का मार्जिन और विंडो के बीच का गैप, दोनों अलग-अलग चालू या बंद किए जा सकते हैं
- **बंद करने तक पैनल खुला रखें** और एक-एक करके विंडो फ़िट करते जाएँ; पैनल सबसे आगे वाली विंडो के साथ-साथ चलता है
- **अपारदर्शिता** — ग्रिड और उसके आसपास के हिस्से के लिए अलग-अलग तय होती है
- **सेटिंग एक्सपोर्ट, इंपोर्ट और रीसेट करें**, लेआउट की सूची और शॉर्टकट समेत
- मेनू बार ऐप, लॉगइन पर अपने-आप खुलना, वैकल्पिक Dock आइकॉन, लाइट और डार्क, 22 भाषाएँ

## macOS और Windows

Waffle macOS और Windows पर चलता है। हर संस्करण अपने सिस्टम के लिए अलग से बनाया गया है, सुविधाएँ एक जैसी हैं।

| रिपॉज़िटरी | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## डाउनलोड

[Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) से DMG डाउनलोड करके खोलें और **Waffle.app** को Applications फ़ोल्डर में खींच दें। पहली बार खोलने पर ऐप ऐक्सेसिबिलिटी की अनुमति (macOS 27 से डिवाइस नियंत्रण और डेटा ऐक्सेस, 27.3 से सिस्टम और ऐप सुरक्षा ओवरराइड) चालू करने का तरीक़ा बताता है। ऐप खुद को अपडेट रखता है।

## आवश्यकताएँ

- macOS 14.0 (Sonoma) या उसके बाद का, Apple Silicon और Intel
- **ऐक्सेसिबिलिटी** की अनुमति ज़रूरी है — macOS 27 से इसी अनुमति का नाम **डिवाइस नियंत्रण और डेटा ऐक्सेस** और
  27.3 से **सिस्टम और ऐप सुरक्षा ओवरराइड** है। दूसरे ऐप्स की विंडो खिसकाने और उनका आकार बदलने की इजाज़त
  macOS सिर्फ़ उन्हीं ऐप्स को देता है जिनके पास यह अनुमति हो। ऐप सिर्फ़ विंडो की जगह और आकार पढ़ता और बदलता है

## बिल्ड करना

```sh
make build     # Xcode से बिल्ड (वॉर्निंग को एरर माना जाता है)
make test      # लेयर के टेस्ट — Domain, DataLayer, Presentation। ऐप नहीं खुलता
make app-test  # वे टेस्ट जिनके लिए ऐप चाहिए — ऐप थोड़ी देर के लिए खुलता है
make check     # जिनकी जाँच कंपाइलर नहीं कर सकता — लेयर की सीमाएँ, प्रोजेक्ट फ़ाइल, कैटलॉग (build के बाद)
```

साइनिंग और ऐप की पहचान से जुड़ी सेटिंग रिपॉज़िटरी में नहीं हैं। पहली बार बिल्ड करने से पहले उदाहरण वाली फ़ाइल कॉपी करें
और उसमें अपनी Apple Developer टीम ID और अपनी बंडल ID भरें। इस फ़ाइल के बिना बिल्ड
`Unable to open base configuration reference file ... Signing.xcconfig` पर रुक जाता है।

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

साइट का पता और कॉपीराइट लाइन देना ज़रूरी नहीं है। इन्हें खाली छोड़ने पर साइट के लिंक और कॉपीराइट लाइन नहीं दिखतीं।
आइकॉन की इमेज न हो, तो ऐप सिस्टम का डिफ़ॉल्ट आइकॉन इस्तेमाल करता है, और मेनू बार सिस्टम का एक सिंबल।

अगर आप ऐप का नाम (`BRAND_NAME`) बदलते हैं, तो Xcode प्रोजेक्ट खोलते समय शेयर की गई स्कीम
(`Waffle.xcodeproj/xcshareddata/xcschemes/`) में भी ऐप का नाम बदल देता है। ऐसा होना अपेक्षित है, और इसे कमिट
करने की ज़रूरत नहीं है।

## संरचना

```
Waffle/                    ऐप टारगेट
├── App/                   एंट्री पॉइंट और कंपोज़िशन रूट। इस पर कुछ भी निर्भर नहीं है
├── Views/                 SwiftUI और AppKit स्क्रीन। ये सिर्फ़ Presentation को जानती हैं
└── Resources/             स्ट्रिंग कैटलॉग, ओपन सोर्स लाइसेंस के मूल पाठ
WaffleTests/               वे टेस्ट जिनके लिए ख़ुद ऐप चाहिए
Packages/WaffleKit/        हर लेयर के लिए एक मॉड्यूल (Swift पैकेज)
├── Sources/Domain/        नियम और यूज़ केस — ग्रिड की गणना, प्लेसमेंट, सेटिंग, लेआउट की सूची — और पोर्ट।
│                          सिर्फ़ Foundation (और CoreGraphics की कोऑर्डिनेट वैल्यू) का इस्तेमाल करता है
├── Sources/DataLayer/     पोर्ट के इम्प्लीमेंटेशन — ऐक्सेसिबिलिटी (AX), स्क्रीन, शॉर्टकट, सेटिंग और उनके सेव
│                          होने का फ़ॉर्मैट, लॉगइन आइटम
├── Sources/Presentation/  व्यू मॉडल और स्क्रीन पर दिखने वाली वैल्यू।
│                          सिर्फ़ यूज़ केस बुलाता है, किसी UI फ़्रेमवर्क को नहीं जानता
└── Tests/                 हर लेयर के टेस्ट — ऐप के बिना चलते हैं
```

डिपेंडेंसी सिर्फ़ बाहर से अंदर की ओर जाती हैं — DataLayer → Domain ← Presentation। लेयर अलग-अलग मॉड्यूल हैं, इसलिए
उल्टी दिशा में किया गया import कंपाइल नहीं होता। जो सीमाएँ कंपाइलर नहीं देख पाता (स्क्रीन सिर्फ़ Presentation का
इस्तेमाल करें, Domain सिर्फ़ Foundation का, वगैरह), उन्हें `make check` जाँचता है — यह जाँच
`scripts/check_layers.py` करती है (नियम `scripts/architecture-rules.json` में हैं, और इस ऐप की लेयर कहाँ हैं,
यह `architecture.json` में)। जहाँ-जहाँ ऐप इन नियमों से हटता है, वे सब जगहें वजह के साथ
`scripts/architecture-exceptions.json` में एक-एक करके दर्ज हैं। कौन-सा इम्प्लीमेंटेशन किस पोर्ट के पीछे है, यह सिर्फ़
एक जगह जानती है: `App/CompositionRoot.swift`। ऐक्सेसिबिलिटी API कॉल `DataLayer` से बाहर नहीं जातीं।

Swift 6 की स्ट्रिक्ट कॉन्करेंसी में शून्य वॉर्निंग ही पैमाना है। वॉर्निंग बंद करने वाली सेटिंग से इन्हें टाला नहीं जाता।

## इस्तेमाल की गई लाइब्रेरी

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — ग्लोबल शॉर्टकट
