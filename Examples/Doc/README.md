# Doc examples

How to use ShortcutKit's doc operations. They assume you have already added ShortcutKit to your package or project as a
dependency and imported it.

| File | Shows |
|---|---|
| `Docs.swift` | Walking every doc, reading content in a format, searching titles, and creating, updating and moving a doc |
| `BulkDocs.swift` | Creating up to 100 docs in one call |

Nothing here changes anything unless you call a create, update, add or remove function. The API has no delete for docs.

The collection operations (`list`, `all`, `create`, `search`) are called on `client.docs`, and an operation on one doc is
called on `client.docs(id)`, including its `collections`, `followers`, `add(to:)` and `remove(from:)`.

| You pass | You get |
|---|---|
| nothing, or `.full` | `Doc.Full`: every field, with the content in the format a get names |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
