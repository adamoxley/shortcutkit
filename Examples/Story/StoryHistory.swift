import Foundation
import ShortcutKit

// A story's history is the list of changes made to its attributes, oldest first by default. One story's history is
// called on `client.stories(id).history`, and the history of up to 100 stories at once on
// `client.stories.history(of:)`. Asking for many stories in one request is far fewer calls than asking for each in
// turn.

/// Walks every change to a story. The pages are fetched as the loop advances. What was added and removed is a
/// `JSONValue` list, because its shape depends on the attribute.
func printTheHistory(of id: Story.ID, with client: ShortcutClient) async throws {
    for try await change in client.stories(id).history.all() {
        let counts = "+\(change.adds.count) -\(change.removes.count)"

        print("\(change.timestamp.formatted())  \(change.attribute.rawValue)  \(counts)")
    }
}

/// Keeps only the changes to the attributes you name, newest first. The filter is sent as `fields`, which the API
/// allows alongside a cursor, so every page of the sequence carries it.
func printWorkflowMoves(of id: Story.ID, with client: ShortcutClient) async throws {
    let history = client.stories(id).history.all(order: .descending, attributes: [.workflowState])

    for try await change in history {
        if case .member(let member)? = change.actor {
            print("\(change.timestamp.formatted())  \(member.name) moved the story")
        }
    }
}

/// Reads what an attribute changed to. A workflow state's id is a number in `adds`.
func workflowStateIDs(of id: Story.ID, with client: ShortcutClient) async throws -> [Double] {
    var ids: [Double] = []

    for try await change in client.stories(id).history.all(attributes: [.workflowState]) {
        for case .number(let value) in change.adds {
            ids.append(value)
        }
    }

    return ids
}

/// The history of many stories in one request. Pass at most 100, and use `attributes` to keep the response small. An
/// empty list, or more than 100, throws `.validation` before anything is sent.
func printTeamMoves(of ids: [Story.ID], with client: ShortcutClient) async throws {
    for try await change in client.stories.history(of: ids).all(attributes: [.team]) {
        print("#\(change.story.id)  \(change.timestamp.formatted())  team changed")
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes only the cursor and the
/// same attributes, because the cursor already stands for the first page's limit and order.
func historyOnePageAtATime(of id: Story.ID, with client: ShortcutClient) async throws {
    var page = try await client.stories(id).history.list(limit: 25, attributes: [.labels])

    while true {
        for change in page.items {
            print("\(change.timestamp.formatted())  \(change.adds)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.stories(id).history.list(after: cursor, attributes: [.labels])
    }
}
