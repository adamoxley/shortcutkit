import Foundation

extension Reaction {
    /// A reaction with every field the API describes, none of them optional.
    ///
    /// The request names every field in ``Reaction/Field``.
    @Entity(Reaction.Field.self)
    public struct Full: Equatable {
        /// The reaction's identifier.
        public let id: Reaction.ID

        /// The emoji of the reaction.
        public let emoji: String

        /// The member who reacted.
        public let author: Member.Slim

        /// The comment reacted to.
        public let comment: Comment.Slim

        /// When the reaction was made.
        public let createdAt: Date

        /// The address of the reaction in the API.
        public let uri: URL
    }
}
