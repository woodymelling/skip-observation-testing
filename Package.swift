// swift-tools-version: 6.1
// This is a Skip (https://skip.dev) package.
import PackageDescription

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
    ],
    targets: [
        .target(name: "ObservationTesting", dependencies: [
            .product(name: "SkipFuseUI", package: "skip-fuse-ui"),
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
