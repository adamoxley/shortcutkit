import Foundation

extension Epic.Health {
    /// A health update in full.
    ///
    /// The API can send null for `text`, `objective` and `epic`, so they are the only optional properties. A response
    /// that leaves any other field out fails to decode.
    @Entity(Epic.Health.Field.self)
    public struct Full: Equatable {
        /// The update's identifier.
        public let id: Epic.Health.ID

        /// How the epic was doing.
        public let status: Status

        /// The text that came with the update, or `nil` if there was none.
        public let text: String?

        /// The member who made the update.
        public let author: Member.Slim

        /// The objective the update is for, or `nil` when it is not for one.
        public let objective: Objective.Slim?

        /// The epic the update is for, or `nil` when the API does not send it.
        public let epic: Epic.Slim?

        /// When the update was made.
        public let createdAt: Date

        /// When the update was last changed.
        public let updatedAt: Date
    }
}
