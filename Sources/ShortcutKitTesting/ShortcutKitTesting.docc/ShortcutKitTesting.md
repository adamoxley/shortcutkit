# ``ShortcutKitTesting``

Test code that uses ShortcutKit without a network.

## Overview

`ShortcutKitTesting` is a separate product, so an app does not ship it. It has what a test needs to run an operation
end to end: a transport that answers from a script, a way to check exactly what was sent, and a way to load real
recorded responses.

Build a client around a ``MockTransport`` and script the response an operation should get:

```swift
let transport = MockTransport()
transport.script(
    .init(method: "GET", path: "/api/v4/acme/epics"),
    reply: try .fixture("epics/list.first-page", in: .module)
)

let client = ShortcutClient(
    identity: Identity(token: "token", workspace: "acme"),
    configuration: Configuration(transport: transport)
)
```

## Topics

### Testing without a network

- ``MockTransport``

### Checking what was sent

- ``expectRequest(_:method:path:query:headers:json:sourceLocation:)``

### Recorded responses

- <doc:RecordedResponses>
- ``Fixture``
- ``FixtureError``
