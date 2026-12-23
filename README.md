# ShortcutKit

![Shortcut API: v4 Beta](https://img.shields.io/badge/Shortcut_API-v4_Beta-D97706?style=for-the-badge)
![SDK: Alpha](https://img.shields.io/badge/SDK-Alpha-7C3AED?style=for-the-badge)
![Swift: 6.3](https://img.shields.io/badge/Swift-6.3-F05138?style=for-the-badge&logo=swift&logoColor=white)

## Description

ShortcutKit is a Swift SDK for the [Shortcut](https://shortcut.com) REST API v4. It lets you work with Shortcut without building URLs, decoding JSON or interpreting HTTP status codes yourself.

- **Purpose-built for Shortcut.** Models its v4 resources and errors as Swift types, without app-specific workflows.
- **Independent.** No UI framework, persistence or app lifecycle assumptions.
- **Predictable.** No caching or logging, and no retries unless you opt in with a `RetryPolicy`; credentials stay out of diagnostics.

For API walkthroughs, see the [usage guide](Docs/Usage.md) and [examples](Examples/).

ShortcutKit covers 250 of the 258 routes in the v4 API. [API coverage](Docs/APICoverage.md) lists every route with how to call it, and marks the ones that aren't supported yet.

## Installation

- **Swift:** 6.3 or later
- **Platforms:** iOS 26 or later, or macOS 27 or later

Add ShortcutKit to your package:

```swift
dependencies: [
    .package(url: "https://github.com/adamoxley/shortcutkit.git", branch: "main")
],
targets: [
    .target(name: "YourTarget", dependencies: [.product(name: "ShortcutKit", package: "shortcutkit")])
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

## Testing your code

`ShortcutKitTesting` is a separate library product with `MockTransport`, a transport that answers each request from a
script and records what was sent, so code built on ShortcutKit can be tested without a network. It ships no fixtures.
Add it to your test target only:

```swift
.testTarget(
    name: "YourTargetTests",
    dependencies: [
        "YourTarget",
        .product(name: "ShortcutKitTesting", package: "shortcutkit"),
    ]
)
```

```swift
let transport = MockTransport()
transport.script(.init(method: "GET", path: "/api/v4/your-workspace-slug/epics/12"), reply: .json(epicJSON))

let client = ShortcutClient(
    identity: Identity(token: "test-token", workspace: "your-workspace-slug"),
    configuration: Configuration(transport: transport)
)
```

## Contributing

Contributions are welcome. Before opening a pull request, run:

```sh
swift test
swiftlint --strict
swift-format lint --strict --recursive Sources Tests Examples
```

Tests use fixtures and `ShortcutKitTesting`'s mock transport; they do not call the live API.

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).

## Disclaimer

ShortcutKit is an unofficial, community-built Swift SDK for the Shortcut REST API. It is not affiliated with, endorsed by, or sponsored by Shortcut. "Shortcut" and related names and marks belong to their owners and are used here only to describe compatibility.

You are responsible for using this SDK and the Shortcut API in line with Shortcut's terms of service, API rules and rate limits. Nothing in this repository changes or overrides them. At this present time the Shortcut API is in beta, and Shortcut may change it in ways that break this SDK. The rate limits and behaviour described here reflect the API at this present time and may change.

## License

ShortcutKit is released under the [MIT License](LICENSE). The license covers this SDK's code only. It grants no rights to Shortcut's API, service, names or marks, and it does not replace Shortcut's terms.

