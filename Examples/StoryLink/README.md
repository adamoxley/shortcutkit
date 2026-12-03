# Story link examples

How to use ShortcutKit's story link operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

| File | Shows |
|---|---|
| `StoryLinks.swift` | Walking every story link, listing a story's links, creating a link, updating it, getting it in full and deleting it |
| `BulkStoryLinks.swift` | Linking, changing and deleting up to 100 story links in one call |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.storyLinks`, and an operation on one link is
called on `client.storyLinks(id)`. The links of a story are listed on `client.stories(id).storyLinks`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `StoryLink.Full`: the same, with when it was made and last changed |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
