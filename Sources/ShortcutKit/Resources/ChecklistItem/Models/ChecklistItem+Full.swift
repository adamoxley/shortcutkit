import Foundation

extension ChecklistItem {
    /// A checklist item in full.
    ///
    /// The API can send null for `completed_at`, `external_id` and `updated_at`, so they are the only optional
    /// properties. A response that leaves any other field out fails to decode.
    @Entity(ChecklistItem.Field.self)
    public struct Full: Equatable {
        /// The item's identifier.
        public let id: ChecklistItem.ID

        /// The item's text.
        public let description: String

        /// Whether the item is done.
        public let completed: Bool

        /// When the item was completed, or `nil` when it is not done.
        public let completedAt: Date?

        /// When the item was made.
        public let createdAt: Date

        /// When the item was last changed, or `nil` when it never was.
        public let updatedAt: Date?

        /// Where the item sits in the checklist.
        public let position: Int

        /// The story the item is on.
        public let story: Story.Slim

        /// The address of the item in the API.
        public let uri: URL

        /// The id the item has in another system, or `nil` when it has none.
        public let externalID: String?

        /// The members the item mentions.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams the item mentions.
        public let mentionedTeams: EmbeddedList<Team.Slim>
    }
}
