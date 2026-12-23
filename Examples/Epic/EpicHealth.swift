import Foundation
import ShortcutKit

// An epic's health updates are called on `client.epics(id).health`, because every health path carries the epic's id. An
// operation returns a `Epic.Health.Full`, as the API does, or your own model
// when you pass its type.

/// Posts a health update. It takes one `Epic.Health.Create` value. Its status is one of the four the API has, and a
/// status the SDK doesn't know yet decodes to `.unknown` and is sent back unchanged, so a new value never crashes an
/// older build. The new update comes back as an `Epic.Health.Full`.
func reportHealth(
    of id: Epic.ID,
    as status: Epic.Health.Status,
    saying text: String?,
    with client: ShortcutClient
) async throws {
    let update = try await client.epics(id).health.create(.init(status: status, text: text))

    print("Posted \(update.status.rawValue) at \(update.createdAt.formatted()).")
}

/// Posts an update and gets it back in another shape, passed after the value. Each is a `Epic.Health.Full`,
/// which has the author and the text as well.
func reportHealthAndReadItBack(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Full {
    try await client.epics(id).health.create(.init(status: .onTrack, text: "Back on schedule."), .full)
}

/// The most recent health update, if the epic has one. Each update is an `Epic.Health.Full`, with its status, text,
/// author and dates.
func latestStatus(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Status? {
    let page = try await client.epics(id).health.list(limit: 1, order: .descending(.createdAt))

    guard let latest = page.items.first else {
        return nil
    }

    return latest.status
}

/// Each is a `Epic.Health.Full`, which has the text and the author as well. Only `text`, `objective` and `epic`
/// are optional, because the API allows null there.
func latestHealth(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Full? {
    let page = try await client.epics(id).health.list(limit: 1, order: .descending(.createdAt))

    return page.items.first
}

/// Walks the epic's whole health history, oldest first. The pages are fetched as the loop advances.
func printHealthHistory(of id: Epic.ID, with client: ShortcutClient) async throws {
    for try await update in client.epics(id).health.all(order: .ascending(.createdAt)) {
        print("\(update.createdAt.formatted())  \(update.status.rawValue)")

        if let text = update.text {
            print("  \(text)")
        }
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes only the shape, because
/// the cursor already stands for the first page's limit and order.
func healthOnePageAtATime(of id: Epic.ID, with client: ShortcutClient) async throws {
    var page = try await client.epics(id).health.list(limit: 10, order: .descending(.createdAt))

    while true {
        for update in page.items {
            print("\(update.createdAt.formatted())  \(update.status.rawValue)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epics(id).health.list(after: cursor)
    }
}

/// One update, when you already have its id from a list. `client.epics(id).health(healthID)` names the update once, as
/// the path does.
func showHealth(_ healthID: Epic.Health.ID, of id: Epic.ID, with client: ShortcutClient) async throws {
    do {
        let update = try await client.epics(id).health(healthID).get()

        print("\(update.author.name): \(update.status.rawValue)")

        if let text = update.text {
            print(text)
        }
    } catch ShortcutError.notFound {
        print("There is no such update.")
    }
}

/// Changes a health update. Only the fields you set are sent, and only the update's author may change it, so anyone
/// else gets `.validation` with no fields. It comes back as an `Epic.Health.Full`. An objective's updates change the
/// same way, with `client.objectives(id).health(healthID).update(with:)`.
func reviseHealth(
    of id: Epic.ID,
    update healthID: Epic.Health.ID,
    to status: Epic.Health.Status,
    with client: ShortcutClient
) async throws -> Epic.Health.Full {
    try await client.epics(id).health(healthID).update(with: .init(status: .set(status)))
}
