import Foundation

/// A reaction to a comment. Its models nest here, and `Reaction.ID` identifies one.
public enum Reaction {
    /// The identifier of a reaction. The API's reaction ids are UUIDs.
    public typealias ID = Identifier<Reaction, UUID>

    /// The API's `ReactionSlim`: an identifier, the emoji, and the reaction's address in the API.
    ///
    /// Other resources embed it, such as a comment's reactions.
    ///
    /// The V4 spec requires every one of these on `ReactionSlim`, so they are read strictly. A slim reaction that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(Reaction.Field.self)
    public struct Slim: Hashable {
        /// The reaction's identifier.
        public let id: Reaction.ID

        /// The emoji of the reaction.
        public let emoji: String

        /// The address of the reaction in the API.
        public let uri: URL

        public init(id: Reaction.ID, emoji: String, uri: URL) {
            self.id = id
            self.emoji = emoji
            self.uri = uri
        }
    }
}
