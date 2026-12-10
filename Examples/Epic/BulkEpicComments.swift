import Foundation
import ShortcutKit

/// Posts up to 100 comments on an epic in one call. The page that comes back holds every new comment, with a nil
/// `uri`, because the API fails when it is asked for. A text outside the limits throws `.validation` before anything is sent, naming the
/// comment by its place in the list, such as `comments[1].text`.
func commentSeveralTimes(on epic: Epic.ID, with client: ShortcutClient) async throws {
    _ = try await client.epics(epic).comments.create([
        .init(text: "Kicking this off."),
        .init(text: "Scope is agreed."),
    ])
}

/// Edits up to 100 comments of an epic in one call, each with its id and the new text. An id that is not a comment of
/// that epic throws `.validation`, and none of them is changed.
func editComments(
    of epic: Epic.ID, _ ids: (Comment.ID, Comment.ID), with client: ShortcutClient
) async throws {
    _ = try await client.epics(epic).comments.update([
        .init(id: ids.0, fields: .init(text: .set("Kicking this off, now with a plan."))),
        .init(id: ids.1, fields: .init(text: .set("Scope is agreed, with one cut."))),
    ])
}

/// Deletes up to 100 comments of an epic in one call. An id that is not a comment of that epic throws `.validation`,
/// and none of them is deleted.
func deleteSeveralComments(of epic: Epic.ID, _ ids: [Comment.ID], with client: ShortcutClient) async throws {
    try await client.epics(epic).comments.delete(ids)
}
