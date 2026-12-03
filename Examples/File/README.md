# File examples

How to use ShortcutKit's file operations. They assume you have already added ShortcutKit to your package or project as a
dependency and imported it.

| File | Shows |
|---|---|
| `Files.swift` | Walking every file, getting one in full, listing a story's files, and deleting one |
| `UploadFiles.swift` | Uploading a large file from disk with progress, handling a failure, uploading several files or bytes in memory, and cancelling |
| `BulkFiles.swift` | Deleting up to 100 files in one call |

Nothing here changes anything unless you call a delete or upload function. The API has no update route for files.

The lists are called on `client.files`, and an operation on one file is called on `client.files(id)`. A story's files
are listed on `client.stories(id).files`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `File.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
