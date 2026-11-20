# Story examples

How to use ShortcutKit's story operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `SearchStories.swift` | Describing a search with typed filters, running it a page at a time or all at once, and combining searches |
| `ListStories.swift` | Walking every story with `for try await`, choosing a shape, order and ids, and paging by hand |
| `GetAStory.swift` | Getting one story with `client.stories(id)` in each shape, and handling one that doesn't exist |
| `CreateAStory.swift` | Creating a story from one typed value: the required fields, then a checklist, links and a position |
| `UpdateAStory.swift` | Changing, clearing, moving and adding to fields in one typed update |
| `DeleteAStory.swift` | Deleting an archived story, and forcing the deletion of one that isn't |
| `RenameFieldsInStoryModel.swift` | Giving the properties of your own model names of your own with `@Key`, and using it to list and update |
| `YourOwnStoryModel.swift` | Defining your own model that declares its fields, and passing its type to `get`, `create` and `update` |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.stories`, and an operation on one story is called on `client.stories(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.slim` | `Story.Slim`: id, name, app URL and URI |
| `.full` | `Story.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
