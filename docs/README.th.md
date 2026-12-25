<p align="center"><img src="../.github/icon.png" width="128" height="128" alt="Waffle"></p>

<h1 align="center">Waffle — ตัวจัดการหน้าต่างที่ง่ายและทรงพลังที่สุด</h1>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="../LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"></a>
</p>

<p align="center"><a href="https://waffle.hobbyworker.me/th/">เว็บไซต์</a> · <a href="https://hobbyworker.me/th/projects/waffle/">บล็อก</a> · <a href="mailto:support@hobbyworker.me">ติดต่อ</a></p>

<p align="center"><a href="../README.md">English</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.es-419.md">Español (Latinoamérica)</a> · <a href="README.fr.md">Français</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.it.md">Italiano</a> · <a href="README.ja.md">日本語</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.pl.md">Polski</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.pt-PT.md">Português (Portugal)</a> · <a href="README.ru.md">Русский</a> · <a href="README.sv.md">Svenska</a> · <b>ไทย</b> · <a href="README.tr.md">Türkçe</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a></p>

Waffle เป็นแอปบนแถบเมนูของ macOS ที่จัดหน้าต่างด้วยตาราง กดปุ่มลัดเพื่อเปิดตารางแล้วเลือกช่อง หน้าต่างด้านหน้าจะปรับเข้าพอดีกับพื้นที่นั้น และยังบันทึกการจัดวางที่ใช้บ่อยไว้กับปุ่มลัดปุ่มเดียวได้

![การจัดหน้าต่างสี่บานด้วย Waffle — สามบานด้วยแผงตาราง บานที่สี่ด้วยการลากไปที่มุมหน้าจอ](../.github/waffle-macos.gif)

ซอร์สโค้ดในที่เก็บนี้ใช้สัญญาอนุญาต MIT แอปที่เผยแพร่มีบางส่วนที่ไม่ได้อยู่ในนี้ ได้แก่ ไอคอน หน้าหนึ่งในหน้าต่างการตั้งค่า และการอัปเดต

## คุณสมบัติ

- **แผงตาราง** — กำหนดจำนวนคอลัมน์และแถวได้ตั้งแต่ 1 ถึง 12 แล้วคลิกช่องเพื่อวางหน้าต่าง ตารางคือภาพย่อของพื้นที่ทำงานบนหน้าจอนั้นตามสัดส่วนจริง ช่องที่เห็นจึงเป็นตำแหน่งที่หน้าต่างจะไปอยู่
- **ปุ่มลัดการจัดวาง** — บันทึกชื่อ พื้นที่บนตาราง และชุดปุ่มที่กดร่วมกันไว้ แล้วหน้าต่างจะไปอยู่ตำแหน่งนั้นได้โดยไม่ต้องเปิดแผง
- **วนหน้าจอ** — กดปุ่มลัดการจัดวางเดิมอีกครั้ง หน้าต่างจะย้ายไปยังตำแหน่งเดียวกันบนจอภาพถัดไป
- **มุม** — ลากหน้าต่างไปหยุดไว้ที่มุมหน้าจอครู่หนึ่ง ตำแหน่งที่ตั้งไว้จะกางออกมา เมื่อปล่อยหน้าต่างลงบนตำแหน่งใด หน้าต่างจะปรับให้พอดีกับพื้นที่นั้น
- **ระยะขอบ** — เปิดหรือปิดระยะขอบที่ขอบหน้าจอและระยะห่างระหว่างหน้าต่างแยกกันได้
- **เปิดแผงค้างไว้จนกว่าจะสั่งปิด** แล้วจัดหน้าต่างทีละบานต่อเนื่องกันได้ โดยแผงจะย้ายตามหน้าต่างด้านหน้าไปด้วย
- **ความทึบ** — ตั้งค่าตารางและพื้นที่รอบตารางแยกกันได้
- **ส่งออก นำเข้า และรีเซ็ตการตั้งค่า** (รวมรายการการจัดวางและปุ่มลัดด้วย)
- แอปบนแถบเมนู เปิดอัตโนมัติเมื่อเข้าสู่ระบบ เลือกแสดงไอคอนใน Dock ได้ มีรูปแบบสว่างและมืด และรองรับ 22 ภาษา

## macOS และ Windows

Waffle ใช้งานได้บน macOS และ Windows แต่ละรุ่นสร้างแยกกันให้เหมาะกับระบบของตัวเอง โดยมีคุณสมบัติเหมือนกัน

| รีโพซิทอรี | GitHub |
|---|---|
| **WaffleApple**<br><img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0A84FF?logo=apple&logoColor=white"> <img alt="Universal: Apple Silicon + Intel" src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-5E5CE6"> <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleApple](https://github.com/hobbyworker/WaffleApple) |
| **WaffleWin**<br><img alt="Windows 10 (2004)+ · 11" src="https://img.shields.io/badge/Windows-10%20(2004)%2B%20·%2011-0078D4?logo=windows&logoColor=white"> <img alt="x64 · ARM64" src="https://img.shields.io/badge/x64%20·%20ARM64-5E5CE6"> <img alt=".NET 10 · WinUI 3" src="https://img.shields.io/badge/.NET%2010-WinUI%203-512BD4?logo=dotnet&logoColor=white"> <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-yellow"> | [github.com/hobbyworker/WaffleWin](https://github.com/hobbyworker/WaffleWin) |

## ดาวน์โหลด

ดาวน์โหลดไฟล์ DMG จาก [Releases](https://github.com/hobbyworker/WaffleApple/releases/latest) เปิดไฟล์แล้วลาก **Waffle.app** ไปไว้ในโฟลเดอร์ Applications เมื่อเปิดครั้งแรก แอปจะพาคุณเปิดสิทธิ์การช่วยการเข้าถึง (ตั้งแต่ macOS 27 เป็นต้นไปชื่อว่าการควบคุมอุปกรณ์และการเข้าถึงข้อมูล และตั้งแต่ 27.3 เป็นต้นไปชื่อว่าการแทนที่การปกป้องของระบบและแอป) และแอปจะอัปเดตตัวเอง

## ข้อกำหนด

- macOS 14.0 (Sonoma) ขึ้นไป บน Apple Silicon และ Intel
- ต้องมีสิทธิ์**การช่วยการเข้าถึง** ตั้งแต่ macOS 27 เป็นต้นไป สิทธิ์เดียวกันนี้ชื่อว่า**การควบคุมอุปกรณ์และการเข้าถึงข้อมูล** และตั้งแต่ 27.3 เป็นต้นไปชื่อว่า**การแทนที่การปกป้องของระบบและแอป** macOS อนุญาตให้ย้ายและปรับขนาดหน้าต่างของแอปอื่นได้เฉพาะแอปที่มีสิทธิ์นี้ แอปนี้อ่านและเปลี่ยนเฉพาะตำแหน่งและขนาดของหน้าต่างเท่านั้น

## การบิลด์

```sh
make build     # บิลด์ผ่าน Xcode (คำเตือนถือเป็นข้อผิดพลาด)
make test      # การทดสอบของเลเยอร์ — Domain, DataLayer, Presentation โดยไม่เปิดแอป
make app-test  # การทดสอบที่ต้องมีแอป — แอปจะเปิดขึ้นครู่หนึ่ง
make check     # สิ่งที่คอมไพเลอร์ตรวจไม่ได้ — ขอบเขตของเลเยอร์, ไฟล์โปรเจกต์, แคตตาล็อก (หลัง build)
```

การตั้งค่าการลงนามและตัวตนของแอปไม่ได้อยู่ในที่เก็บ ก่อนบิลด์ครั้งแรก ให้คัดลอกไฟล์ตัวอย่างแล้วกรอก Team ID ของ Apple Developer และ Bundle ID ของคุณเอง ถ้าไม่มีไฟล์นี้ การบิลด์จะหยุดที่ `Unable to open base configuration reference file ... Signing.xcconfig`

```sh
cp Signing.xcconfig.example Signing.xcconfig
```

ที่อยู่เว็บไซต์และบรรทัดลิขสิทธิ์จะใส่หรือไม่ก็ได้ ถ้าเว้นว่างไว้ แอปจะไม่มีลิงก์ไปยังเว็บไซต์และบรรทัดลิขสิทธิ์ ถ้าไม่มีภาพไอคอน แอปจะใช้ไอคอนทั่วไปของระบบ ส่วนแถบเมนูจะใช้สัญลักษณ์ของระบบ

ถ้าเปลี่ยนชื่อแอป (`BRAND_NAME`) เมื่อเปิดโปรเจกต์ Xcode จะแก้ชื่อแอปใน scheme ที่แชร์ (`Waffle.xcodeproj/xcshareddata/xcschemes/`) เป็นชื่อนั้นด้วย ซึ่งเป็นเรื่องที่คาดไว้แล้ว และไม่จำเป็นต้อง commit

## โครงสร้าง

```
Waffle/                    target ของแอป
├── App/                   จุดเริ่มต้นและ composition root; ไม่มีส่วนใดพึ่งพาส่วนนี้
├── Views/                 หน้าจอ SwiftUI และ AppKit; รู้จักเฉพาะ Presentation
└── Resources/             แคตตาล็อกสตริง, ต้นฉบับสัญญาอนุญาตโอเพนซอร์ส
WaffleTests/               การทดสอบที่ต้องมีแอป
Packages/WaffleKit/        หนึ่งโมดูลต่อหนึ่งเลเยอร์ (Swift package)
├── Sources/Domain/        กฎและ use case — การคำนวณตาราง, การวางหน้าต่าง, การตั้งค่า, รายการการจัดวาง — และ port;
│                          ใช้เฉพาะ Foundation (และค่าพิกัดของ CoreGraphics)
├── Sources/DataLayer/     implementation ของ port — การช่วยการเข้าถึง (AX), หน้าจอ, ปุ่มลัด, การตั้งค่าและรูปแบบการจัดเก็บ, รายการเข้าสู่ระบบ
├── Sources/Presentation/  view model และค่าที่หน้าจอวาด; เรียกใช้เฉพาะ use case และไม่รู้จักเฟรมเวิร์ก UI
└── Tests/                 การทดสอบของแต่ละเลเยอร์ — ทำงานโดยไม่ต้องมีแอป
```

การพึ่งพาชี้จากด้านนอกเข้าด้านในเท่านั้น — DataLayer → Domain ← Presentation เลเยอร์แยกกันเป็นโมดูล import ที่ชี้กลับทิศจึงคอมไพล์ไม่ผ่าน ส่วนเส้นแบ่งที่คอมไพเลอร์มองไม่เห็น (หน้าจอใช้เฉพาะ Presentation, Domain ใช้เฉพาะ Foundation เป็นต้น) `make check` จะเป็นผู้ตรวจ โดยตัวที่ตรวจคือ `scripts/check_layers.py` (กฎอยู่ใน `scripts/architecture-rules.json` ส่วนตำแหน่งของเลเยอร์ในแอปนี้อยู่ใน `architecture.json`) จุดที่ออกนอกกฎมีบันทึกไว้ทีละรายการพร้อมเหตุผลใน `scripts/architecture-exceptions.json` มีเพียง `App/CompositionRoot.swift` ที่เดียวที่รู้ว่า implementation ใดอยู่เบื้องหลัง port ใด การเรียก API การช่วยการเข้าถึงจะไม่ออกไปนอก `DataLayer`

มาตรฐานคือไม่มีคำเตือนเลยภายใต้ strict concurrency ของ Swift 6 และจะไม่เลี่ยงคำเตือนด้วยการตั้งค่าที่ปิดคำเตือน

## ไลบรารีที่ใช้

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — ปุ่มลัดทั่วระบบ
