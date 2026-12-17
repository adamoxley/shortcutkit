# Epics examples

How to use ShortcutKit's epic operations. Each file is one task, written as it would be in your own code, so they assume
you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `CreateAClient.swift` | Making a client, observing its requests, and giving it a transport of your own |
| `HandleErrors.swift` | Every way a call can fail, and what each case means |
| `SearchEpics.swift` | Describing an epic search with typed filters, running it a page at a time or all at once |
| `ListEpics.swift` | Walking every epic with `for try await`, choosing a shape, and paging by hand |
| `GetAnEpic.swift` | Getting one epic with `client.epics(id)` in each shape, and handling one that doesn't exist |
| `UpdateAnEpic.swift` | Changing, clearing and adding to fields in one typed update |
| `CreateAndDeleteAnEpic.swift` | Creating an epic from one typed value, in each shape, and deleting one |
| `EpicMembers.swift` | Listing every follower and owner of an epic, and the objectives it belongs to |
| `YourOwnEpicModel.swift` | Defining your own model that declares its fields, and passing its type to `all`, `get` and `update` |
| `EpicHealth.swift` | Posting a health update from one typed value, changing one, listing, walking and paging health, getting one update, in each shape |
| `EpicHistory.swift` | Walking an epic's changes, filtered by attribute, and the history of several epics at once |
| `YourOwnHealthModel.swift` | Defining your own model that declares its fields, and passing its type to `all`, `get` and `create` |
| `EpicComments.swift` | Posting a comment or a reply, walking and paging comments and replies, getting, editing and deleting one |
| `YourOwnCommentModel.swift` | Defining your own model that declares its fields, and passing its type to `all` and `create` |
| `EpicStories.swift` | Walking and paging the stories in an epic, choosing a shape, and searching them instead |
| `EpicWorkflow.swift` | Reading the workflow and its states in each shape, walking and paging the states |
| `YourOwnWorkflowModel.swift` | Defining your own models for the workflow and its states |
| `BulkEpics.swift` | Updating and deleting up to 100 epics in one call |
| `BulkEpicComments.swift` | Posting, editing and deleting up to 100 comments of an epic in one call |

Nothing here changes anything unless you call a create, update, delete, health or comment function.

The collection operations are called on `client.epics`, and an operation on one epic is called on `client.epics(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Epic.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
