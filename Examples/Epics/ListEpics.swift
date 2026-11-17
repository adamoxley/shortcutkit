import Foundation
import ShortcutKit

/// Prints one line per epic, walking every page. A `for try await` loop is all it takes: there is no cursor to manage.
/// `.full` returns an `Epic.Full` with every field. Every property but `id` is optional, because a field the API leaves
/// out reads as `nil` and the observer is told, so one missing field never fails the page.
func listEpics(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(.full, limit: 50, order: .descending(.updatedAt)) {
        let name = epic.name ?? "(unnamed)"
        let state = epic.state?.name ?? "no state"
        let owners = epic.owners?.items.compactMap(\.name).joined(separator: ", ") ?? ""
        let stories = epic.stories.map { "\($0.total) stories" } ?? ""

        print("#\(epic.id)  \(name)  [\(state)]  \(owners)  \(stories)")
    }
}

/// With no shape given, an epic is an `Epic.Slim`: an id and a name.
func listEpicNames(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all() {
        print(epic.name ?? "(unnamed)")
    }
}

/// The same list one page at a time, for when you decide when the next page is fetched. A later page takes the cursor
/// and no options, because the cursor already stands for the first page's limit, order and filter.
func listEpicsOnePageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.epics.list(limit: 25, archived: .include)

    while true {
        for epic in page.items {
            print(epic.name ?? "(unnamed)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epics.list(after: cursor)
    }
}
