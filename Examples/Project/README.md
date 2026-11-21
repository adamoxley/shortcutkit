# Project examples

How to use ShortcutKit's project operations. Each file is one task, written as it would be in your own code, so they
assume you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `ListProjects.swift` | Walking every project with `for try await`, choosing a shape and whether archived ones count, and listing a project's followers and stories |
| `ManageAProject.swift` | Getting, creating, updating and deleting one project |

Nothing here changes anything unless you call a create, update or delete function.

The collection operations (`list`, `all`, `create`) are called on `client.projects`, and an operation on one project is
called on `client.projects(id)`. The projects of a workflow are listed on `client.workflows(id).projects`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.slim` | `Project.Slim`: id, name, app URL and URI |
| `.full` | `Project.Full`: every field, optional only where the API allows null |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
