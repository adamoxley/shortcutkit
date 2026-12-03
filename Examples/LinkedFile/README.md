# Linked file examples

How to use ShortcutKit's linked file operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

| File | Shows |
|---|---|
| `LinkedFiles.swift` | Walking every linked file, listing a story's linked files, creating, updating and deleting one |
| `BulkLinkedFiles.swift` | Creating, updating and deleting up to 100 linked files in one call |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.linkedFiles`, and an operation on one linked
file is called on `client.linkedFiles(id)`. A story's linked files are listed on `client.stories(id).linkedFiles`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `LinkedFile.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
