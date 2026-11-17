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

Every shape follows the v4 spec. A property is optional only where the spec allows the API to send `null`, such as a
member's `emailAddress` or an epic's `deadline`. If a field the spec does not allow to be null is missing, null or of an
unexpected type, the decode throws a `ShortcutError.decoding` that names the field, and the page it is in fails with it.

A `Selection` makes every property but `id` optional, because you choose the fields. A property is `nil` when you did
not ask for it. A field you did ask for is read the same way as in `Slim` and `Full`: it must be there unless the spec
allows null, and throws if it is not. So `nil` on a field you asked for means the API sent null, or left the field out,
where the spec allows null.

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

