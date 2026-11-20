import Foundation
import ShortcutKit

/// Walks every objective with `for try await`, which fetches a page at a time as you read. Without a shape each one is
/// an `Objective.Slim`. Archived objectives are left out unless you ask for them.
func printEveryObjective(with client: ShortcutClient) async throws {
    for try await objective in client.objectives.all() {
        print("#\(objective.id)  \(objective.name)")
    }
}

/// Chooses a shape and includes archived objectives. `.full` returns an `Objective.Full` for each. A limit outside 1
/// to 100 throws `.validation` before anything is sent.
func printEveryObjectiveWithItsState(with client: ShortcutClient) async throws {
    let objectives = client.objectives.all(.full, limit: 50, order: .descending(.updatedAt), archived: .include)

    for try await objective in objectives {
        print("#\(objective.id)  \(objective.name)  [\(objective.state.rawValue)]  \(objective.epics.total) epics")
    }
}

/// Pages by hand. A later page takes only the cursor, because the cursor already stands for the first page's options,
/// so pass the shape the first page used.
func printObjectivesAPageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.objectives.list(limit: 25)

    while true {
        for objective in page.items {
            print("#\(objective.id)  \(objective.name)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.objectives.list(after: cursor)
    }
}
