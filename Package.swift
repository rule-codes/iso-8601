// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-8601",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 8601", targets: ["ISO 8601"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/parser", branch: "main", traits: ["Map", "IteratorLeaves", "Product", "Skip", "Append", "Either", "Iterator"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "ISO 8601",
            dependencies: [
                .product(name: "ISO", package: "iso"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "ISO 8601 Tests",
            dependencies: [
                .target(name: "ISO 8601"),
                .product(name: "Time", package: "time"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
