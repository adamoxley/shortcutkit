# Members examples

How to use ShortcutKit's member operations, and how to choose what comes back. Each file is one task, written as it
would be in your own code, so they assume you have already added ShortcutKit to your package or project as a dependency
and imported it.

| File | Shows |
|---|---|
| `WhoAmI.swift` | Asking who the token belongs to, and telling a rejected token from a forbidden one |
| `ListMembers.swift` | Walking every member with `for try await`, sorting, including disabled members, and paging by hand |
| `GetAMember.swift` | Getting one member with `client.members(id)`, the shapes `.full` and `.fields`, and getting an id from an epic |
| `YourOwnMemberModel.swift` | Defining your own model that declares its fields, and passing its type to `list`, `all` and `get` |

The collection operations are called on `client.members`, and an operation on one member is called on
`client.members(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.slim` | `Member.Slim`: id and name, not optional |
| `.full` | `Member.Full`: every field, not optional except `emailAddress` |
| `.fields([...])` | `Member.Selection`: the fields you name, every property but `id` optional |
| `MyModel.self` | your own model that conforms to `FieldsModel` |

Nothing here changes anything: every member operation reads.
