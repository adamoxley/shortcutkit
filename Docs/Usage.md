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
corresponding `Slim` and `Full` models. You can also define a model of your own with the fields your use case needs.

Members show how these three choices work. [List Members](https://developer.shortcut.com/api/rest/v4#List-Members) and
[Get Member](https://developer.shortcut.com/api/rest/v4#Get-Member) can return a slim member, a full member, or your own
model. The slim form is the default.

The fields of a `Slim` or `Full` model are the ones the v4 API defines for that entity, so check the entity in the
[v4 API reference](https://developer.shortcut.com/api/rest/v4) to see which fields a model has.

| SDK result | What comes back | v4 reference |
|---|---|---|
| `Member.Slim` | ID, name and URI | [MemberSlim](https://developer.shortcut.com/api/rest/v4#MemberSlim) |
| `Member.Full` | Every field available | [Member](https://developer.shortcut.com/api/rest/v4#Member) |
| Your own model | The fields your model declares | [Field Filtering](https://developer.shortcut.com/api/rest/v4#Field-Filtering) and [Member](https://developer.shortcut.com/api/rest/v4#Member) |

```swift
// Member.Slim: id, name and uri
let slim = try await client.members(id).get()

// Member.Full: every field available
let full = try await client.members(id).get(.full)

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

The choices differ in which fields they ask the API for, and a request for fewer fields transfers less data. `Slim` asks
for the ID, name and URI that the API's `MemberSlim` has, `Full` asks for every field, and your own model asks for the
fields in its `fields`.

### Comparing the three

| | `Slim` | `Full` | Your own model |
|---|---|---|---|
| **Choose it when** | You need the fields the API defines for its slim form. | You need every field of the entity. | You need a limited set of fields. |
| **Properties** | The properties match the API's slim entity, where the entity has a slim form. A property is optional only where the spec allows null for that field. | Every property is non-optional except the ones the spec allows to be null, such as a member's `emailAddress` or an epic's `deadline`. | Whatever you declare. |
| **Benefit** | The smallest typed result, with no optionals to handle. | Every field, typed as the spec defines it. | Non-optional properties for exactly the fields you need. |
| **Cost** | You get only the fields the API defines for its slim form. | The largest response, because every field is requested. | You declare the struct. The compiler checks each property against the field's name and type. |
| **If the API changes a field** | A field the spec does not allow to be null that is missing, null or of an unexpected type throws a `ShortcutError.decoding` that names the field. | A field the spec does not allow to be null that is missing, null or of an unexpected type throws a `ShortcutError.decoding` that names the field. | Your model decides which fields it reads. A property for a field that cannot be null throws a `ShortcutError.decoding` when the field is missing, and a property for a field that can be null reads as `nil`. Keeping the model matched to the API is up to you. |

### When a field is missing

Every model the SDK provides follows the v4 spec. A property is optional only where the spec allows the API to send
`null`, such as a member's `emailAddress` or an epic's `deadline`. If a field the spec does not allow to be null is
missing, null or of an unexpected type, the decode throws a `ShortcutError.decoding` that names the field, and the page
it is in fails with it.

If you want fewer fields than `Slim` has, or fewer than `Full` asks for, use a model of your own, such as `MemberContact`
above. A property for a field that cannot be null makes the decode throw, and fail the page, if the API leaves that
field out. A property for a field the spec allows to be `null` is optional, which is why `MemberContact` has an optional
`emailAddress`.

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
| `fieldDropped` | When a response field has an unexpected type and is left out of the decoded model. The event names the expected type and field path, not its value. |

The observer callback may run on any thread. If it updates UI state, hand that work to the main actor.

## Examples

Runnable, commented [member examples](../Examples/Members) cover `whoami`, listing, getting one member, shapes and your
own models.

