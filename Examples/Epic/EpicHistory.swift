import Foundation
import ShortcutKit

// An epic's history is each change to one of its attributes, oldest first by default. It is called on
// `client.epics(id).history`, or on `client.epics.history(of:)` for up to 100 epics at once.

/// Prints every change to an epic's state, newest first. A page holds the changes, and `all` fetches the pages as it is
/// read. The attribute filter is the API's `fields`, so a later page takes it again.
func printStateChanges(of id: Epic.ID, with client: ShortcutClient) async throws {
    for try await change in client.epics(id).history.all(order: .descending, attributes: [.epicState]) {
        print(change.timestamp.formatted(), change.adds, change.removes)
    }
}

/// The history of several epics in one request, which is far fewer calls than one request per epic.
func recentChanges(of ids: [Epic.ID], with client: ShortcutClient) async throws -> [EpicHistory.Change] {
    try await client.epics.history(of: ids).list(limit: 50).items
}
