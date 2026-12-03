# Objective examples

How to use ShortcutKit's objective operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `SearchObjectives.swift` | Searching objectives by words, leaving some out, and walking every match |
| `ListObjectives.swift` | Walking every objective with `for try await`, choosing a shape and whether archived ones count, and paging by hand |
| `ManageAnObjective.swift` | Getting, creating, updating and deleting one objective |
| `YourOwnObjectiveModel.swift` | Defining your own model that declares its fields, and passing its type to `get`, `create` and `update` |
| `ObjectiveHealth.swift` | Reading an objective's current health, posting an update, and walking its history |
| `ObjectiveKeyResults.swift` | Listing an objective's key results and working out its average progress |
| `ObjectiveOwners.swift` | Listing every owner of an objective, and checking whether a member owns it |
| `ObjectiveEpics.swift` | Listing the epics in an objective, which the API answers in the slim form |
| `BulkObjectives.swift` | Creating, updating and deleting up to 100 objectives in one call |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.objectives`, and an operation on one
objective is called on `client.objectives(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Objective.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
