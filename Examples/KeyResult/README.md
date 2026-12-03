# Key result examples

How to use ShortcutKit's key result operations. They assume you have already added ShortcutKit to your package or project
as a dependency and imported it.

| File | Shows |
|---|---|
| `KeyResults.swift` | Walking every key result, getting one and reading its values by kind, recording a new value, and marking a boolean key result done |
| `YourOwnKeyResultModel.swift` | Defining your own model that asks for `measure` by name |

Nothing here changes anything unless you call an update function.

The collection operations (`list` and `all`) are called on `client.keyResults`, and an operation on one key result (`get`
and `update`) is called on `client.keyResults(id)`. The key results of one objective are called on
`client.objectives(id).keyResults`.

A key result's `measure` holds its initial, current and target values in the type of its kind: a `Decimal` for `percent`
and `numeric`, and a `Bool` for `boolean`. A number has at most two decimal places, and a value of the wrong kind throws
`.validation`.
