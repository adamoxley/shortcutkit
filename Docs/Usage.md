# Using ShortcutKit

## Quick start

Create a client with your Shortcut API token and workspace slug:

```swift
import ShortcutKit

let client = ShortcutClient(identity: Identity(token: token, workspace: "your-workspace-slug"))

let whoami = try await client.whoami()
```

`whoami` contains the member, workspace and scopes associated with the token.
See the v4 [Get Whoami](https://developer.shortcut.com/api/rest/v4#Get-Whoami) endpoint.

## Choosing what comes back

ShortcutKit represents v4 entities with type-safe Swift models. Where the API has slim and full forms, the SDK offers
corresponding `Slim` and `Full` models. You can also select fields for a request or define a model with the fields your
use case needs.

Members show how these choices work. [List Members](https://developer.shortcut.com/api/rest/v4#List-Members) and
[Get Member](https://developer.shortcut.com/api/rest/v4#Get-Member) can return a slim member, a full member, or a
selection of fields. The slim form is the default.

| SDK result | What comes back | v4 reference |
|---|---|---|
| `Member.Slim` | ID and name | [MemberSlim](https://developer.shortcut.com/api/rest/v4#MemberSlim) |
| `Member.Full` | Every field available | [Member](https://developer.shortcut.com/api/rest/v4#Member) |
| `Member.Selection` | The fields you request | [Field Filtering](https://developer.shortcut.com/api/rest/v4#Field-Filtering) and [Member](https://developer.shortcut.com/api/rest/v4#Member) |

```swift
// Member.Slim: id and name
let slim = try await client.members(id).get()

// Member.Full: every field available
let full = try await client.members(id).get(.full)

// Member.Selection: only the fields you name
let selected = try await client.members(id).get(.fields([.isDisabled]))
```

The shapes differ in which fields they ask the API for, and a request for fewer fields transfers less data. `Slim`
asks for the ID and name, `Full` asks for every field, and `Selection` asks only for the fields you name.

### When a field is missing

`Slim` and `Full` follow the v4 spec. A property is optional only where the spec allows the API to send `null`, such as
a member's `emailAddress` or an epic's `deadline`, and every other property is not optional. If a response leaves one of
those out, the decode throws a `ShortcutError.decoding` that names the field, and the page it is in fails with it.

`Selection` decodes leniently. Every property but `id` is optional, and a field that is missing, `null` or of an
unexpected type reads as `nil`. The rest of the item, and its page, still decode, so a change to one field never fails
the request. The embedded members inside an epic's `Selection` are lenient `Member.Selection` values too. A response
without an `id` still fails, because an item can't be told apart from the others without one.

The client's [observer](#observer) is told when a field you asked for in a `Selection` is not what the API should send.
Its `fieldDropped` event carries a reason:

| Reason | When |
|---|---|
| `missing` | The field was asked for and the response does not have it. |
| `null` | The field was asked for and is `null`, although the API does not allow null for it. |
| `invalidType` | The field has a value of an unexpected type, such as a number where a string was expected. |

A `null` for a field the API allows to be null is not reported, because that is how the API says nothing is set. A field
you did not ask for is never reported. A Debug build also stops on an `invalidType` drop, so a broken API change is
noticed in development.

If you would rather not handle optionals in a `Selection`, define a model of your own that declares the fields it needs,
and pass its type where you would pass a shape. Your model decodes itself, so it chooses how strict to be. A property
declared without `decodeIfPresent` makes the decode throw, and fail the page, if the API leaves that field out. Your
model must also handle fields the [v4 Member schema](https://developer.shortcut.com/api/rest/v4#Member) allows
to be `null`. Here, `emailAddress` is optional and uses `decodeIfPresent` because the API allows a null email address:

```swift
struct MemberContact: FieldsModel {
    static var fields: Fields<Member.Field> { [.name, .emailAddress] }

    let id: Member.ID
    let name: String
    let emailAddress: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Member.Field.self)

        id = try container.decode(Member.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        emailAddress = try container.decodeIfPresent(String.self, forKey: .emailAddress)
    }
}

let contact = try await client.members(id).get(MemberContact.self)
```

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

The Shortcut API token passed to `Identity` is kept out of error descriptions and `Observer` events. It is also omitted
from the client's and identity's debug output.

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
    case .fieldDropped(let type, let keyPath, let reason):
        print("Field \(keyPath) (\(type)): \(reason)")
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
| `fieldDropped` | When a field you asked for in a `Selection` is missing, is null where the API does not allow null, or has an unexpected type, and reads as `nil`. The event names the expected type, the field path and the reason, never its value. |

The observer callback may run on any thread. If it updates UI state, hand that work to the main actor.

## Examples

Runnable, commented [member examples](../Examples/Members) cover `whoami`, listing, getting one member, shapes and your
own models.

