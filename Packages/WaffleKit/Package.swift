// swift-tools-version: 6.2
import PackageDescription

// The app's layers. Dependencies point inwards — DataLayer → Domain ← Presentation — so a layer that
// reaches outwards does not compile. The app target holds the screens (Views/) and the composition root
// (App/CompositionRoot.swift), the one place that links all three.
//
// The data layer is `DataLayer`, not `Data`: a module named Data would shadow Foundation's `Data`.
//
// As strict as the app target: Swift 6 language mode, every warning an error, and imports that must be
// written in the file that uses them.
let strict: [SwiftSetting] = [
    .treatAllWarnings(as: .error),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "WaffleKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "DataLayer", targets: ["DataLayer"]),
        .library(name: "Presentation", targets: ["Presentation"]),
    ],
    dependencies: [
        // Exact, so a version changes only here. KeyboardShortcuts is the app's too — its recorders
        // are views — and resolves to the same.
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", exact: "3.1.0"),
    ],
    targets: [
        .target(name: "Domain", swiftSettings: strict),
        .target(
            name: "DataLayer",
            dependencies: ["Domain", .product(name: "KeyboardShortcuts", package: "KeyboardShortcuts")],
            swiftSettings: strict),
        .target(name: "Presentation", dependencies: ["Domain"], swiftSettings: strict),
        // Stand-ins for the ports (windows, screens, tiling, the mouse, keys, settings, files, the system)
        // and a scratch settings domain, for the layers' tests. In no product, so the app can't link it.
        .target(name: "PortFakes", dependencies: ["Domain"], path: "Tests/PortFakes", swiftSettings: strict),
        .testTarget(name: "DomainTests", dependencies: ["Domain", "PortFakes"], swiftSettings: strict),
        .testTarget(name: "DataLayerTests", dependencies: ["DataLayer", "Domain", "PortFakes"], swiftSettings: strict),
        .testTarget(name: "PresentationTests", dependencies: ["Presentation", "Domain", "PortFakes"], swiftSettings: strict),
    ]
)
