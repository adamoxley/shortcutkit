// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "ShortcutKit",
    platforms: [
        .iOS(.v26),
        .macOS("27.0")
    ],
    products: [
        .library(
            name: "ShortcutKit",
            targets: ["ShortcutKit"]
        ),
        .library(
            name: "ShortcutKitTesting",
            targets: ["ShortcutKitTesting"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-http-types", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "Transport",
            dependencies: [
                .product(name: "HTTPTypes", package: "swift-http-types"),
                .product(name: "HTTPTypesFoundation", package: "swift-http-types"),
            ]
        ),
        .target(
            name: "ShortcutKit",
            dependencies: ["Transport"]
        ),
        .target(
            name: "ShortcutKitTesting",
            dependencies: ["ShortcutKit"]
        ),
        .testTarget(
            name: "ShortcutKitTests",
            dependencies: ["ShortcutKit", "ShortcutKitTesting", "Transport"],
            resources: [.process("Fixtures")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
