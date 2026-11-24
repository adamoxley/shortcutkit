// swift-tools-version: 6.3

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "shortcutkit",
    platforms: [
        .iOS(.v26),
        .macOS("27.0"),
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
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "600.0.0"..<"700.0.0"),
    ],
    targets: [
        .macro(
            name: "ShortcutKitMacros",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "ShortcutKit",
            dependencies: [
                "ShortcutKitMacros",
                .product(name: "HTTPTypes", package: "swift-http-types"),
                .product(name: "HTTPTypesFoundation", package: "swift-http-types"),
            ]
        ),
        .target(
            name: "ShortcutKitTesting",
            dependencies: ["ShortcutKit"],
            resources: [.copy("Samples")]
        ),
        .testTarget(
            name: "ShortcutKitMacrosTests",
            dependencies: [
                "ShortcutKitMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "ShortcutKitTests",
            dependencies: ["ShortcutKit", "ShortcutKitTesting"],
            resources: [.copy("Fixtures")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
