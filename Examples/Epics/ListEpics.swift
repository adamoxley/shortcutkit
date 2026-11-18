import Foundation
import ShortcutKit

/// Prints one line per epic, walking every page. A `for try await` loop is all it takes: there is no cursor to manage.
/// `.full` returns an `Epic.Full`: every field, optional only where the API allows null.
func listEpics(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(.full, limit: 50, order: .descending(.updatedAt)) {
        let owners = epic.owners.items.map(\.name).joined(separator: ", ")

        print(
            "#\(epic.id)  \(epic.name)  [\(epic.epicState.name ?? "no state")]  \(owners)  \(epic.stories.total) stories"
        )
    }
}

/// With no shape given, an epic is an `Epic.Slim`: an id, a name, and the epic's addresses on the web and in the
/// API. None of them is optional.
func listEpicNames(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all() {
        print(epic.name)
    }
}

/// The same list one page at a time, for when you decide when the next page is fetched. A later page takes the cursor
/// and no options, because the cursor already stands for the first page's limit, order and filter.
func listEpicsOnePageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.epics.list(limit: 25, archived: .include)

    while true {
        for epic in page.items {
            print(epic.name)
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epics.list(after: cursor)
    }
}
