import Foundation
import ShortcutKit

/// Walks every iteration with `for try await`, which fetches a page at a time as you read. Without a shape each one is
/// an `Iteration.Full`.
func printEveryIteration(with client: ShortcutClient) async throws {
    for try await iteration in client.iterations.all() {
        print("#\(iteration.id)  \(iteration.name)")
    }
}

/// Chooses an order. Each is an `Iteration.Full`, and a list can be ordered by
/// `updatedAt` or `startDate`. A limit outside 1 to 100 throws `.validation` before anything is sent.
func printTheLatestIterations(with client: ShortcutClient) async throws {
    for try await iteration in client.iterations.all(limit: 50, order: .descending(.startDate)) {
        print("#\(iteration.id)  \(iteration.name)  \(iteration.startDate) to \(iteration.endDate)")
    }
}

/// Pages by hand. A later page takes only the cursor, because the cursor already stands for the first page's options,
/// so it takes none of them again.
func printIterationsAPageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.iterations.list(limit: 25)

    while true {
        for iteration in page.items {
            print("#\(iteration.id)  \(iteration.name)  \(iteration.stories.total) stories")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.iterations.list(after: cursor, .full)
    }
}
