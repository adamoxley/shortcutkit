import Foundation
import ShortcutKit

// A comment's reactions are called on `client.stories(id).comments(commentID).reactions`. An operation returns a
// `Reaction.Slim` when no shape is given, a `Reaction.Full` for `.full`, or your own model when you pass its type. The
// emoji travels as the short-code the API uses, such as `:tada:`. The SDK has no emoji lookup.

/// Reacts to a comment from one `Reaction.Create` value. The new reaction comes back with the id you need to remove it.
func react(
    to commentID: Comment.ID,
    on id: Story.ID,
    with emoji: String,
    client: ShortcutClient
) async throws -> Reaction.Slim {
    try await client.stories(id).comments(commentID).reactions.create(.init(emoji: emoji))
}

/// Lists who reacted with what. `.full` returns a `Reaction.Full`, which has the author and the date as well.
func printReactions(to commentID: Comment.ID, on id: Story.ID, with client: ShortcutClient) async throws {
    for try await reaction in client.stories(id).comments(commentID).reactions.all(.full) {
        print("\(reaction.author.name) reacted with \(reaction.emoji) at \(reaction.createdAt.formatted())")
    }
}

/// Removes a reaction by its id. A missing one throws `.notFound`.
func removeReaction(
    _ reactionID: Reaction.ID,
    from commentID: Comment.ID,
    on id: Story.ID,
    with client: ShortcutClient
) async throws {
    try await client.stories(id).comments(commentID).reactions(reactionID).delete()
}
