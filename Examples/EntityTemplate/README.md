# Entity template examples

How to use ShortcutKit's entity template operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

An entity template is Shortcut's story template: a name, and story fields saved under it. The API stores and manages the
templates, and does not apply them. The request that creates a story has no template option, so to start a story from a
template, read the template and fill in a story yourself, as the Shortcut app does. A story made that way is not linked to
the template. `createAStory(from:named:in:with:)` shows it.

| File | Shows |
|---|---|
| `EntityTemplates.swift` | Walking every template, reading what a template stores, creating a story from one, creating a template, changing and clearing the story fields it stores, and deleting one |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.entityTemplates`, and an operation on one template
is called on `client.entityTemplates(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `EntityTemplate.Full`: every field, with the stored story fields in `storyContents` |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
| `BulkEntityTemplates.swift` | Creating, updating and deleting up to 100 templates in one call |

The API lets a call ask for `story_contents` as a whole only, not for a part of it.
