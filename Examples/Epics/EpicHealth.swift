import Foundation
import ShortcutKit

/// Posts a health update. Its status is one of the four the API has, and a status the SDK doesn't know yet decodes to
/// `.unknown` and is sent back unchanged, so a new value never crashes an older build. With no shape given, the new
/// update comes back as an `Epic.Health.Slim`.
func reportHealth(
    of id: Epic.ID,
    as status: Epic.Health.Status,
    saying text: String?,
    with client: ShortcutClient
) async throws {
    let update = try await client.epics(id).health.create(.init(status: status, text: text))

    print("Posted \(update.status.rawValue) at \(update.createdAt.formatted()).")
}

/// The most recent health update, if the epic has one. `.full` returns an `Epic.Health.Full`, which has the text and
/// the author as well. Only `text`, `objective` and `epic` are optional, because the API allows null there.
func latestHealth(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Full? {
    let page = try await client.epics(id).health.list(.full, limit: 1, order: .descending(.createdAt))

    return page.items.first
}

/// Asks for only the fields you need. The result is an `Epic.Health.Selection`, so every property but `id` is optional.
func latestHealthText(of id: Epic.ID, with client: ShortcutClient) async throws -> String? {
    let page = try await client.epics(id).health.list(.fields([.text]), limit: 1, order: .descending(.createdAt))

    return page.items.first?.text
}

/// One update, when you already have its id from a list.
func showHealth(_ healthID: Epic.Health.ID, of id: Epic.ID, with client: ShortcutClient) async throws {
    let update = try await client.epics(id).health(healthID).get(.full)

    print("\(update.author.name): \(update.status.rawValue) \(update.text ?? "")")
}
