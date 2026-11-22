import Foundation

extension StoryHistory {
    /// One change to one attribute of a story.
    ///
    /// The V4 spec requires every field except `action` and `actor`, so a response that leaves another out fails to
    /// decode. What was added and removed is untyped in the spec, so it is a ``JSONValue`` list whose shape depends on
    /// the attribute.
    public struct Change: Decodable, Hashable, Sendable {
        /// The transaction the change was part of. Changes made together share it.
        public let transactionID: UUID

        /// When the change happened.
        public let timestamp: Date

        /// The attribute that changed.
        public let attribute: Attribute

        /// The story that changed.
        public let story: Story.Slim

        /// What was added to the attribute.
        public let adds: [JSONValue]

        /// What was removed from the attribute.
        public let removes: [JSONValue]

        /// Whether the change created, updated or deleted the attribute, or `nil` when the API does not say.
        public let action: Action?

        /// Who made the change, or `nil` when the API cannot tell.
        public let actor: Actor?

        private enum CodingKeys: String, CodingKey {
            case transactionID = "tx_id"
            case timestamp
            case attribute
            case story = "entity"
            case adds
            case removes
            case action
            case actor
        }
    }
}
