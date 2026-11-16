# Epics examples

How to use ShortcutKit's epic operations. Each file is one task, written as it would be in your own code, so they assume
you have already added ShortcutKit to your package or project as a dependency and imported it.

| File | Shows |
|---|---|
| `CreateAClient.swift` | Making a client, observing its requests, and giving it a transport of your own |
| `HandleErrors.swift` | Every way a call can fail, and what each case means |
| `ListEpics.swift` | Walking every epic with `for try await`, and paging by hand |
| `GetAnEpic.swift` | Getting one epic and handling one that doesn't exist |
| `UpdateAnEpic.swift` | Changing, clearing and adding to fields in one typed update |
| `EpicHealth.swift` | Posting and reading health updates |
| `EpicWorkflow.swift` | Reading the epic workflow and its states |

Nothing here changes anything unless you call an update or a health function.
