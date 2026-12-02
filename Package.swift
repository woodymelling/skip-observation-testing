// swift-tools-version: 6.1
// This is a Skip (https://skip.dev) package.
import PackageDescription

let buildingForAndroid = (Context.environment["TARGET_OS_ANDROID"] ?? "0") != "0"

let package = Package(
    name: "observation-testing",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ObservationTesting", type: .dynamic, targets: ["ObservationTesting"]),
    ],
    dependencies: [
        .package(url: "https://github.com/skiptools/skip.git", branch: "feature/body-observation-tracking"),
        .package(url: "https://github.com/skiptools/skip-fuse-ui.git", branch: "feature/body-observation-tracking"),
        .package(url: "https://github.com/skiptools/skip-model", branch: "feature/body-observation-tracking"),

        .package(url: "https://github.com/pointfreeco/swift-sharing", from: "2.0.0"),
        .package(url: "https://github.com/pointfreeco/sqlite-data", exact: "1.13.0"),
        .package(url: "https://github.com/pointfreeco/swift-structured-queries", exact: "0.39.2"),
        .package(url: "https://github.com/groue/GRDB.swift", exact: "7.12.1"),
    ],
    targets: [
        .target(name: "ObservationTesting", dependencies: [
            .product(
                name: "SkipFuseUI",
                package: "skip-fuse-ui",
                // Keep the Android shim out of other packages' canImport(SwiftUI) checks.
                moduleAliases: buildingForAndroid ? ["SwiftUI": "SkipSwiftUICompatibility"] : nil
            ),
            .product(name: "SQLiteData", package: "sqlite-data"),
            .product(name: "GRDB", package: "GRDB.swift"),
            "Models",
            .product(name: "Sharing", package: "swift-sharing"),
        ], resources: [.process("Resources")], plugins: [.plugin(name: "skipstone", package: "skip")]),

            .target(
                name: "Models",
                dependencies: [
                    .product(name: "Sharing", package: "swift-sharing"),
                ]
            )
    ]
)
