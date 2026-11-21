# Version control examples

How to use ShortcutKit's repository, branch, commit and pull request operations. They assume you have already added
ShortcutKit to your package or project as a dependency and imported it. All four are read-only in the API.

| File | Shows |
|---|---|
| `VersionControl.swift` | Walking every repository, listing a repository's branches, commits and pull requests, and listing a story's pull requests |

The lists are called on `client.repositories`, `client.branches`, `client.commits` and `client.pullRequests`, and an
operation on one is called on `client.repositories(id)` and so on. A story's branches, commits and pull requests are
listed on `client.stories(id).branches`, `.commits` and `.pullRequests`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.slim` | `Repository.Slim`, `Branch.Slim` or `Commit.Slim`: id, the name or message, and the URI |
| nothing, for pull requests | `PullRequest.Summary`: the pull request's own fields, with its `title` |
| `.full` | the `Full` model of the type: every field the spec describes |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
