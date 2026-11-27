import Foundation

/// An emoji reaction to a comment.
public enum Reaction {
    /// The identifier of a reaction. The API's reaction ids are UUIDs.
    public typealias ID = Identifier<Reaction, UUID>

    /// A short form of a reaction, which other resources embed, such as a comment's reactions.
    ///
    /// Every property is required, so a slim reaction that leaves one out fails to decode, and so does the item that
    /// holds it.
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
