# Label examples

How to use ShortcutKit's label operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `ListLabels.swift` | Walking every label with `for try await`, choosing a shape and whether archived ones count, paging by hand, and listing an epic's or a story's labels |
| `ManageALabel.swift` | Getting, creating, updating and deleting one label |
| `YourOwnLabelModel.swift` | Defining your own model that declares its fields, and passing its type to `all` and `get` |
| `BulkLabels.swift` | Creating, updating and deleting up to 100 labels in one call |
| `LabelEpicsAndStories.swift` | Walking the stories and the epics that have a label |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.labels`, and an operation on one label is
called on `client.labels(id)`. The labels of an epic or a story are listed on `client.epics(id).labels` and
`client.stories(id).labels`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Label.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
