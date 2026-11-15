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
        .testTarget(
            name: "ShortcutKitTests",
            dependencies: ["ShortcutKit", "Transport"],
            resources: [.copy("Fixtures")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
