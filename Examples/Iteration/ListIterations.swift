import Foundation
import ShortcutKit

/// Walks every iteration with `for try await`, which fetches a page at a time as you read. Without a shape each one is
/// an `Iteration.Slim`.
func printEveryIteration(with client: ShortcutClient) async throws {
    for try await iteration in client.iterations.all() {
        print("#\(iteration.id)  \(iteration.name)")
    }
}

/// Chooses a shape and an order. `.full` returns an `Iteration.Full` for each, and a list can be ordered by
/// `updatedAt` or `startDate`. A limit outside 1 to 100 throws `.validation` before anything is sent.
func printTheLatestIterations(with client: ShortcutClient) async throws {
    for try await iteration in client.iterations.all(.full, limit: 50, order: .descending(.startDate)) {
        print("#\(iteration.id)  \(iteration.name)  \(iteration.startDate) to \(iteration.endDate)")
    }
}

/// Pages by hand. A later page takes only the cursor, because the cursor already stands for the first page's options,
/// so pass the shape the first page used.
func printIterationsAPageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.iterations.list(.full, limit: 25)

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
