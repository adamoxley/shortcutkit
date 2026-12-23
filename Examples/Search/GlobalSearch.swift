import Foundation
import ShortcutKit

// One query searches epics, stories, iterations, objectives and docs together. Each result is a `Search.Result` that
// holds the entity as its `Full` model, as the API answers. The query takes the same operators as the Shortcut search
// box, such as `is:epic owner:adam`. The API has no `fields` filter or ordering here, and results come grouped by kind.

/// Finds anything that matches, and prints what each result is.
func searchEverything(for query: String, with client: ShortcutClient) async throws {
    let page = try await client.search.list(query)

    for result in page.items {
        print(describe(result))
    }
}

/// Reads a result. The switch is exhaustive, so a kind added later is a compile error here. A kind this version of the
/// SDK doesn't know is `.unknown`, and it doesn't fail the page.
func describe(_ result: Search.Result) -> String {
    switch result {
    case .epic(let epic):
        return "Epic \(epic.name)"
    case .story(let story):
        return "Story \(story.name)"
    case .iteration(let iteration):
        return "Iteration \(iteration.name)"
    case .objective(let objective):
        return "Objective \(objective.name)"
    case .doc(let doc):
        guard let title = doc.title else {
            return "Doc \(doc.id)"
        }

        return "Doc \(title)"
    case .unknown(let entityType):
        return "Something new: \(entityType)"
    }
}

/// Searches only some kinds, with a larger page. An empty query, no kinds or a limit outside 1 to 100 throws
/// `.validation` before anything is sent.
func searchEpicsAndDocs(for query: String, with client: ShortcutClient) async throws -> Page<Search.Result> {
    try await client.search.list(query, in: [.epic, .doc], limit: 25)
}

/// Walks every page. A later page takes only the cursor, because the API rejects a cursor sent with anything else.
func searchByPage(for query: String, with client: ShortcutClient) async throws -> Int {
    var page = try await client.search.list(query, limit: 50)
    var found = page.items.count

    while let cursor = page.nextCursor {
        page = try await client.search.list(after: cursor)
        found += page.items.count
    }

    return found
}

/// The same walk, as a sequence that fetches a page as you read it.
func searchEveryResult(for query: String, with client: ShortcutClient) async throws -> [Search.Result] {
    var results: [Search.Result] = []

    for try await result in client.search.all(query, in: [.story], limit: 100) {
        results.append(result)
    }

    return results
}
