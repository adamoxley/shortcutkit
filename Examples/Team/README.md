# Team examples

How to use ShortcutKit's team operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `ListTeams.swift` | Walking every team with `for try await`, choosing a shape and whether archived ones count, listing a team's members and stories, and listing the teams of an epic or a member |
| `ManageATeam.swift` | Getting, creating, updating and archiving one team |
| `YourOwnTeamModel.swift` | Defining your own model that declares its fields, and passing its type to `all` |
| `MentionedTeams.swift` | Listing every team mentioned in a story, and naming a comment to list its mentions |
| `BulkTeams.swift` | Creating and updating up to 100 teams in one call |

Nothing here changes anything unless you call a create or update function.

The collection operations (`list`, `all`, `create`) are called on `client.teams`, and an operation on one team is called
on `client.teams(id)`. The API has no delete for teams: archive one with `update`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Team.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
