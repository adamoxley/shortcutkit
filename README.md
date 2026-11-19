# ShortcutKit

![Shortcut API: v4 Beta](https://img.shields.io/badge/Shortcut_API-v4_Beta-D97706?style=for-the-badge)
![SDK: Alpha](https://img.shields.io/badge/SDK-Alpha-7C3AED?style=for-the-badge)
![Swift: 6.3](https://img.shields.io/badge/Swift-6.3-F05138?style=for-the-badge&logo=swift&logoColor=white)

## Description

ShortcutKit is a Swift SDK for the [Shortcut](https://shortcut.com) REST API v4. It lets you work with Shortcut without building URLs, decoding JSON or interpreting HTTP status codes yourself.

- **Purpose-built for Shortcut.** Models its v4 resources and errors as Swift types, without app-specific workflows.
- **Independent.** No UI framework, persistence or app lifecycle assumptions.
- **Predictable.** No automatic retries, caching or logging; credentials stay out of diagnostics.

For API walkthroughs, see the [usage guide](Docs/Usage.md) and [examples](Examples/).

## Installation

- **Swift:** 6.3 or later
- **Platforms:** iOS 26 or later, or macOS 27 or later

Add ShortcutKit to your package:

```swift
dependencies: [
    .package(url: "https://github.com/adamoxley/shortcut-kit.git", branch: "main")
],
targets: [
    .target(name: "YourTarget", dependencies: [.product(name: "ShortcutKit", package: "shortcut-kit")])
]
```

In Xcode, choose **File → Add Package Dependencies** and enter the repository URL.

## Configuration

Create a client with a Shortcut API token and workspace slug:

```swift
import ShortcutKit

let client = ShortcutClient(
    identity: Identity(token: token, workspace: "your-workspace-slug")
)
```

The default transport is an ephemeral `URLSession`. Use `Configuration` to provide a different transport, a base URL or a
user agent, and to attach an [Observer](Docs/Usage.md#observer) for request events.

## Contributing

Contributions are welcome. Before opening a pull request, run:

```sh
swift test
swiftlint --strict
swift-format lint --strict --recursive Sources Tests Examples
```

Tests use fixtures and a mock transport; they do not call the live API.

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).

## License

ShortcutKit is released under the [MIT License](LICENSE).

