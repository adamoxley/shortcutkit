import Foundation
import ShortcutKit

/// Prints one line per epic, walking every page. A `for try await` loop is all it takes: there is no cursor to manage.
func listEpics(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(limit: 50, order: .updatedAt(.descending)) {
        let state = epic.state?.name ?? "no state"
        let owners = epic.owners?.items.compactMap(\.name).joined(separator: ", ") ?? ""
        let stories = epic.stories.map { "\($0.total) stories" } ?? ""

        print("#\(epic.id)  \(epic.name ?? "(unnamed)")  [\(state)]  \(owners)  \(stories)")
    }
}

/// The same list one page at a time, for when you decide when the next page is fetched. A later page takes only the
/// cursor, because the cursor already stands for the first page's limit, order and filter.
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
