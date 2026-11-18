import Foundation
import ShortcutKit

// An epic's health updates are called on `client.epics(id).health`, because every health path carries the epic's id. An
// operation returns an `Epic.Health.Slim` when no shape is given, an `Epic.Health.Full` for `.full`, an
// `Epic.Health.Selection` for `.fields([...])`, or your own model when you pass its type.

/// Posts a health update. It takes one `Epic.Health.Create` value. Its status is one of the four the API has, and a
/// status the SDK doesn't know yet decodes to `.unknown` and is sent back unchanged, so a new value never crashes an
/// older build. With no shape given, the new update comes back as an `Epic.Health.Slim`.
func reportHealth(
    of id: Epic.ID,
    as status: Epic.Health.Status,
    saying text: String?,
    with client: ShortcutClient
) async throws {
    let update = try await client.epics(id).health.create(.init(status: status, text: text))

    print("Posted \(update.status.rawValue) at \(update.createdAt.formatted()).")
}

/// Posts an update and gets it back in another shape, passed after the value. `.full` returns an `Epic.Health.Full`,
/// which has the author and the text as well.
func reportHealthAndReadItBack(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Full {
    try await client.epics(id).health.create(.init(status: .onTrack, text: "Back on schedule."), .full)
}

/// Posts an update and asks for only the field you need. The result is an `Epic.Health.Selection`, so every property
/// but `id` is optional.
func reportHealthAndReadItsDate(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Selection {
    try await client.epics(id).health.create(.init(status: .atRisk), .fields([.createdAt]))
}

/// The most recent health update, if the epic has one. With no shape given, each update is an `Epic.Health.Slim`: an
/// id, a status and two dates, none of them optional.
func latestStatus(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Status? {
    let page = try await client.epics(id).health.list(limit: 1, order: .descending(.createdAt))

    return page.items.first?.status
}

/// `.full` returns an `Epic.Health.Full`, which has the text and the author as well. Only `text`, `objective` and `epic`
/// are optional, because the API allows null there.
func latestHealth(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Full? {
    let page = try await client.epics(id).health.list(.full, limit: 1, order: .descending(.createdAt))

    return page.items.first
}

/// Asks for only the fields you need. The result is an `Epic.Health.Selection`, so every property but `id` is optional.
func latestHealthText(of id: Epic.ID, with client: ShortcutClient) async throws -> String? {
    let page = try await client.epics(id).health.list(.fields([.text]), limit: 1, order: .descending(.createdAt))

    return page.items.first?.text
}

/// Walks the epic's whole health history, oldest first. The pages are fetched as the loop advances.
func printHealthHistory(of id: Epic.ID, with client: ShortcutClient) async throws {
    for try await update in client.epics(id).health.all(.full, order: .ascending(.createdAt)) {
        print("\(update.createdAt.formatted())  \(update.status.rawValue)  \(update.text ?? "")")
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
        let update = try await client.epics(id).health(healthID).get(.full)

        print("\(update.author.name): \(update.status.rawValue) \(update.text ?? "")")
    } catch ShortcutError.notFound {
        print("There is no such update.")
    }
}
