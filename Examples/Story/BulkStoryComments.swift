import Foundation
import ShortcutKit

/// Posts up to 100 comments on a story in one call. The page that comes back holds every new comment. A text outside
/// the limits throws `.validation` before anything is sent, naming the comment by its place in the list, such as
/// `comments[1].text`.
func commentSeveralTimes(on story: Story.ID, with client: ShortcutClient) async throws {
    _ = try await client.stories(story).comments.create([
        .init(text: "Looks good to me."),
        .init(text: "Ship it."),
    ])
}

/// Edits up to 100 comments of a story in one call, each with its id and the new text. An id that is not a comment of
/// that story throws `.validation`, and none of them is changed.
func editComments(
    of story: Story.ID, _ ids: (Comment.ID, Comment.ID), with client: ShortcutClient
) async throws {
    _ = try await client.stories(story).comments.update([
        .init(id: ids.0, fields: .init(text: .set("Looks good to me, with one change."))),
        .init(id: ids.1, fields: .init(text: .set("Ship it, after the checks."))),
    ])
}

/// Deletes up to 100 comments of a story in one call. An id that is not a comment of that story throws `.validation`,
/// and none of them is deleted.
func deleteSeveralComments(of story: Story.ID, _ ids: [Comment.ID], with client: ShortcutClient) async throws {
    try await client.stories(story).comments.delete(ids)
}
