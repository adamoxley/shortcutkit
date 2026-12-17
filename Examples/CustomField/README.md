# Custom field examples

How to use ShortcutKit's custom field operations. They assume you have already added ShortcutKit to your package or
project as a dependency and imported it.

| File | Shows |
|---|---|
| `CustomFields.swift` | Walking every custom field, getting one with its values, adding a value, listing the stories that use a field, and deleting one |
| `CreateACustomField.swift` | Creating an enum custom field with its values |
| `BulkCustomFields.swift` | Updating and deleting up to 100 custom fields in one call |

Nothing here changes anything unless you call an update or delete function.

The lists, and the bulk `update` and `delete`, are called on `client.customFields`, and an operation on one is called on
`client.customFields(id)`. The API has no create route for custom fields.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `CustomField.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
