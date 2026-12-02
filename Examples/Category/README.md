# Category examples

How to use ShortcutKit's category operations. They assume you have already added ShortcutKit to your package or project
as a dependency and imported it.

| File | Shows |
|---|---|
| `Categories.swift` | Walking every category, listing the objectives in one, creating, archiving and deleting one |
| `BulkCategories.swift` | Creating, updating and deleting up to 100 categories in one call |

Nothing here changes anything unless you call a create, update or delete function.

`Category` is also the name of an Objective-C type that Foundation brings in on Apple platforms, so in a file that imports
Foundation, write `ShortcutKit.Category` where you name the type, as the examples do.

The collection operations (`list`, `all`, `create`, and the bulk `update` and `delete`) are called on
`client.categories`, and an operation on one category is called on `client.categories(id)`. An objective's categories are listed on `client.objectives(id).categories`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Category.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
