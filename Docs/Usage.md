# Using ShortcutKit

## Quick start

Create a client with your Shortcut API token and workspace slug:

```swift
import ShortcutKit

let client = ShortcutClient(identity: Identity(token: token, workspace: "your-workspace-slug"))

let whoami = try await client.whoami()
```

`whoami` contains the member, workspace, scopes, default workflow and default workflow state for the token.
See the v4 [Get Whoami](https://developer.shortcut.com/api/rest/v4#Get-Whoami) endpoint.

## What comes back

Each operation returns the type the v4 API names for that route. Listing or getting a member returns a `Member.Full`,
with every field the v4 [Member](https://developer.shortcut.com/api/rest/v4#Member) schema describes. Where the API
embeds a smaller form inside another entity, such as the members of an epic, the SDK has a `Slim` model for it, like
`Member.Slim` for [MemberSlim](https://developer.shortcut.com/api/rest/v4#MemberSlim).

```swift
// Member.Full: every field the API describes
let member = try await client.members(id).get()

// Your own model: only the fields it declares, as the types it declares
let contact = try await client.members(id).get(MemberContact.self)
```

`MemberContact` is a type you write. Mark it with `@Entity` and give it the properties you want, named after the
resource's fields. The macro writes the list of fields to request, and the decoding. It must have an `id` of type
`Member.ID`. Here, `emailAddress` is a `String?` because the
[v4 Member schema](https://developer.shortcut.com/api/rest/v4#Member) allows a null email address:

```swift
@Entity(Member.Field.self)
struct MemberContact {
    let id: Member.ID
    let name: String
    let emailAddress: String?
}
```

Each property is read with the field of the same name from `Member.Field`, which holds the API's name for the field and
the type of its value. A property that is not a field of `Member` does not compile, and neither does one whose type
differs from the field's: `emailAddress` as a `String` fails, because the API allows null there. A property of an
optional type for a field that cannot be null is read as required. A stored property with a default value is not
read.

`@Entity` is a Swift macro, so building ShortcutKit also builds the
[swift-syntax](https://github.com/swiftlang/swift-syntax) package it uses. If you would rather not use it, conform to
`FieldsModel` by hand: declare `static var fields: Fields<Member.Field>`, and write `init(from:)` decoding each property
with `FieldContainer<Member.Field>(decoder)` and the descriptors, such as `container.decode(Member.Field.name)`.

A model of your own asks the API for only the fields it declares, which transfers less data than the full entity.

### When a field is missing

Every model the SDK provides follows the v4 spec. A property is optional only where the spec allows the API to send
`null`, such as a member's `emailAddress` or an epic's `deadline`. If a field the spec does not allow to be null is
missing, null or of an unexpected type, the decode throws a `ShortcutError.decoding` that names the field, and the page
it is in fails with it.

If you want fewer fields than `Full` has, use a model of your own, such as `MemberContact` above. A property for a field
that cannot be null makes the decode throw, and fail the page, if the API leaves that field out. A property for a field
the spec allows to be `null` is optional, which is why `MemberContact` has an optional `emailAddress`.

To fetch one member, pass its typed ID to `client.members(id)`.

## Lists and pages

ShortcutKit provides two ways to retrieve a paginated collection of entities: `list` and `all`. The member examples
below use v4's [List Members](https://developer.shortcut.com/api/rest/v4#List-Members) endpoint.

### Request one page with `list`

Choose `list` when you want to control pagination, such as loading more results on demand. Each call returns one page
and, when there are more results, a cursor for the next page. For example, with members:

```swift
var page = try await client.members.list(limit: 25)

for member in page.items {
    print(member.name)
}

// When you need another page:
if let cursor = page.nextCursor {
    page = try await client.members.list(after: cursor)
}
```

### Iterate over every page with `all`

Choose `all` when you want to process the whole collection without managing cursors. It fetches pages as iteration
advances. For example, with members:

```swift
for try await member in client.members.all() {
    print(member.name)
}
```

## Errors

ShortcutKit reports API and transport failures as `ShortcutError` cases, so you can handle the ones that matter to your
app. Cancelling a task throws Swift's `CancellationError`.

```swift
do {
    let member = try await client.members(id).get()
    print(member.name)
} catch ShortcutError.notFound {
    print("Member not found.")
} catch ShortcutError.rateLimited {
    print("Request limit reached.")
}
```

An error that came from an HTTP response carries a `ShortcutError.Response` with the request's `method` and `path`, the
`status` and the server's `message`. So `"\(error)"` reads `not found (GET /api/v4/acme/stories/5, HTTP 404)`, which says
which call failed. The path never includes the query, so a cursor or search text isn't in it.

The path names the request, not the thing that was missing. A `notFound` for `/epics/101/comments/7001` is the same
whether the epic or the comment doesn't exist, so a handler for it should treat both as possible. The server's `message`
may say more, and it is on the same `Response`.

A `validation` error names the rejected fields, each with what the API expected of it, when the API says. A `forbidden`
error's `Response.restriction` says when the cause is a feature the workspace has switched off or its plan, rather than
a permission the token lacks.

```swift
} catch ShortcutError.validation(let fields, _) {
    print(fields?.map { "\($0.name): \($0.reason ?? "invalid")" } ?? [])
} catch ShortcutError.forbidden(let response) where response.restriction == .featureDisabled(tag: "docs") {
    print("Docs are switched off in this workspace.")
}
```

The Shortcut API token passed to `Identity` is kept out of error descriptions and `Observer` events. It is also omitted
from the client's and identity's debug output.

## Retries

A client doesn't retry a failed request unless you give it a `RetryPolicy`. This keeps the number of requests it sends in
your hands, and Shortcut allows 200 a minute.

```swift
let client = ShortcutClient(
    identity: Identity(token: token, workspace: "your-workspace-slug"),
    configuration: Configuration(retry: .standard)
)
```

`.standard` retries up to twice, waiting half a second and then a second, each wait with jitter, and never more than 30
seconds. Build your own with `RetryPolicy(maximumRetries:initialDelay:maximumDelay:)`.

| Failure | Retried for |
|---|---|
| HTTP 429 | every request. The API turned it away before running it, so repeating it can't run it twice. It waits for `Retry-After` when the response has one. |
| HTTP 500 to 599 | `GET` only |
| A timeout, a dropped connection, or a host that can't be reached | `GET` only |

A write is not repeated after a server failure or a dropped connection, because the API may have run it and the
repeat could run it twice. A `Retry-After` longer than `maximumDelay` ends the retrying, so you get the 429 and its
`RateLimit` straight away. A cancelled task is never retried, and cancelling during a wait stops it. Each retry is
reported to the `Observer`.

## Observer

Pass an `Observer` in the client's `Configuration` to receive events about requests and responses. ShortcutKit does not
log these events itself; you decide whether to log them, count them, or ignore them.

```swift
let observer = Observer { event in
    switch event {
    case .request(let method, let url, _):
        print("\(method) \(url.path)")
    case .response(_, let status):
        print("HTTP \(status)")
    case .failure:
        print("Request failed before a response arrived")
    case .retry(_, let attempt, let delay):
        print("Retry \(attempt) in \(delay)")
    case .fieldDropped(let type, let keyPath):
        print("Dropped \(keyPath): expected \(type)")
    }
}

let client = ShortcutClient(
    identity: Identity(token: token, workspace: "your-workspace-slug"),
    configuration: Configuration(observer: observer)
)
```

| Event | When it arrives |
|---|---|
| `request` | Before a request is sent; credential headers are redacted. |
| `response` | When a response arrives, including an HTTP error response. |
| `failure` | When a request fails or is cancelled before a response arrives. |
| `retry` | When a failed request is about to be sent again, with which retry it is and how long the client waits. See [Retries](#retries). |
| `fieldDropped` | When a response field has an unexpected type and is left out of the decoded model. The event names the expected type and field path, not its value. |

The observer callback may run on any thread. If it updates UI state, hand that work to the main actor.

## Examples

Runnable, commented [member examples](../Examples/Member) cover `whoami`, listing, getting one member and your
own models.

