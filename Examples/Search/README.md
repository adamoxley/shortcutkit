# Search examples

How to use ShortcutKit's workspace search. They assume you have already added ShortcutKit to your package or project as
a dependency and imported it.

| File | Shows |
|---|---|
| `GlobalSearch.swift` | Searching epics, stories, iterations, objectives and docs with one query, choosing the kinds, paging, and reading each result |

Nothing here changes anything.

Search is called on `client.search`. To search one kind by its fields, use that kind's own search, such as
`client.epics.search(...)`.
