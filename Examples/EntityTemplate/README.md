# Entity template examples

How to use ShortcutKit's entity template operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

An entity template is a saved starting point for a story: a name, and the contents a story made from it starts with, such
as its type, estimate, owners, labels and checklist items. The API manages the templates. It has no route that makes a
story from one.

| File | Shows |
|---|---|
| `EntityTemplates.swift` | Walking every template, reading what a template sets, creating one, changing and clearing parts of its story, and deleting one |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.entityTemplates`, and an operation on one template
is called on `client.entityTemplates(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `EntityTemplate.Full`: every field, with the story's contents in `storyContents` |
| `MyModel.self` | your own model that conforms to `FieldsModel` |

The API lets a call ask for `story_contents` as a whole only, not for a part of it.
