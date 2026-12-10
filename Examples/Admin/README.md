# Admin examples

How to use ShortcutKit's admin operations. They assume you have already added ShortcutKit to your package or project
as a dependency and imported it. Every operation needs a token with the `admin` scope.

| File | Shows |
|---|---|
| `Tokens.swift` | Walking every API token of the workspace, and deleting one |

Nothing here changes anything unless you call a delete function.

The lists are called on `client.admin.tokens`, and an operation on one token is called on `client.admin.tokens(id)`.

What a list returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `WorkspaceToken.Full`: every field the SDK reads, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
