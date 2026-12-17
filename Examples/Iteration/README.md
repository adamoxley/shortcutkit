# Iteration examples

How to use ShortcutKit's iteration operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `SearchIterations.swift` | Searching iterations by words, leaving some out, and walking every match |
| `ListIterations.swift` | Walking every iteration with `for try await`, choosing a shape and order, and paging by hand |
| `ToggleIterations.swift` | Turning the Iterations feature on and off for the workspace |
| `ManageAnIteration.swift` | Getting, creating, updating and deleting one iteration |
| `IterationFollowers.swift` | Listing every follower of an iteration |
| `IterationStories.swift` | Reading every story in an iteration |
| `IterationLabels.swift` | Reading every label on an iteration |
| `IterationAssociatedTeams.swift` | Reading the teams that have stories in an iteration without being associated with it |
| `CurrentIterations.swift` | Reading the iterations in progress for the signed-in member, and handling there being none |
| `YourOwnIterationModel.swift` | Defining your own model that declares its fields, and passing its type to `get`, `create` and `update` |
| `BulkIterations.swift` | Creating, updating and deleting up to 100 iterations in one call |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.iterations`, and an operation on one
iteration is called on `client.iterations(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Iteration.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
