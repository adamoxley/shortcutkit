import Foundation
import ShortcutKit

// A story's comments are called on `client.stories(id).comments`, because every comment path carries the story's id. An
// operation returns a `StoryComment.Full`, as the API does, or your own model when you pass its type.

/// Posts a comment. It takes one `StoryComment.Create` value, and only the text is needed. The new comment comes
/// back as a `StoryComment.Full`.
func comment(on id: Story.ID, saying text: String, with client: ShortcutClient) async throws -> StoryComment.Full {
    try await client.stories(id).comments.create(.init(text: text))
}

/// Replies to a comment by naming its parent. The API allows one level of replies, so a reply to a reply is rejected
/// with `.validation`. Reply to the top-level comment instead.
func reply(
    to parent: Comment.ID,
    on id: Story.ID,
    saying text: String,
    with client: ShortcutClient
) async throws -> StoryComment.Full {
    try await client.stories(id).comments.create(.init(text: text, parentCommentID: parent))
}

/// Walks the story's top-level comments in thread order. The pages are fetched as the loop advances. A comment that was
/// deleted has no id and no text, so both are optional and a deleted one is skipped.
func printComments(on id: Story.ID, with client: ShortcutClient) async throws {
    for try await comment in client.stories(id).comments.all(order: .ascending(.position)) {
        guard let text = comment.text else {
            continue
        }

        print(text)
    }
}

/// A `StoryComment.Full` has the author, the dates, the parent comment, the reactions and the mentions as well as the
/// text. The embedded lists hold the first few items only: read a list's total for the count.
func printCommentsWithTheirAuthors(on id: Story.ID, with client: ShortcutClient) async throws {
    for try await comment in client.stories(id).comments.all() {
        guard let text = comment.text else {
            continue
        }

        print("\(comment.author.name): \(text)  [\(comment.reactions.total) reactions]")
    }
}

/// The replies to one comment are listed on `replies`. A reply has none of its own.
func printReplies(to parent: Comment.ID, on id: Story.ID, with client: ShortcutClient) async throws {
    for try await reply in client.stories(id).comments(parent).replies.all() {
        guard let text = reply.text else {
            continue
        }

        print("  \(reply.author.name): \(text)")
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes only the cursor, because
/// the cursor already stands for the first page's limit and order, so pass the shape the first page used.
func commentsOnePageAtATime(on id: Story.ID, with client: ShortcutClient) async throws {
    var page = try await client.stories(id).comments.list(limit: 10)

    while true {
        for comment in page.items {
            guard let text = comment.text else {
                continue
            }

            print(text)
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.stories(id).comments.list(after: cursor)
    }
}

/// One comment, when you already have its id from a list. `client.stories(id).comments(commentID)` names the comment
/// once, as the path does. A missing comment throws `.notFound`.
func showComment(_ commentID: Comment.ID, on id: Story.ID, with client: ShortcutClient) async throws {
    do {
        let comment = try await client.stories(id).comments(commentID).get()

        guard let text = comment.text else {
            print("That comment was deleted.")
            return
        }

        print("\(comment.author.name): \(text)")
    } catch ShortcutError.notFound {
        print("There is no such comment.")
    }
}

/// Changes the text and leaves everything else. Only what you set is sent.
func editComment(_ commentID: Comment.ID, on id: Story.ID, to text: String, with client: ShortcutClient) async throws {
    _ = try await client.stories(id).comments(commentID).update(with: .init(text: .set(text)))
}

/// Deletes a comment. A missing one throws `.notFound`.
func deleteComment(_ commentID: Comment.ID, on id: Story.ID, with client: ShortcutClient) async throws {
    try await client.stories(id).comments(commentID).delete()
}
