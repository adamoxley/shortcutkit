# Collection examples

How to use ShortcutKit's collection operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

| File | Shows |
|---|---|
| `Collections.swift` | Walking every collection, listing only your favorites, creating a collection, and favoriting and unfavoriting one |

Nothing here changes anything unless you call a create, favorite or unfavorite function.

In a file that imports ShortcutKit, `Collection` means the SDK's type, and the standard library's protocol is written
`Swift.Collection`.

The collection operations (`list`, `all`, `create`) are called on `client.collections`, and an operation on one
collection is called on `client.collections(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.slim` | `Collection.Slim`: id, name and URI |
| `.full` | `Collection.Full`: every field, with the parent collection optional |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
