import Foundation

extension Category {
    /// A category in full.
    ///
    /// The API can send null for `color` and `external_id`, so they are the only optional properties. A response that
    /// leaves any other field out fails to decode.
    @Entity(Category.Field.self)
    public struct Full: Equatable {
        /// The category's identifier.
        public let id: Category.ID

        /// The category's name.
        public let name: String

        /// Whether the category is archived.
        public let archived: Bool

        /// The category's color as a hex code such as `#6515dd`, or `nil` when it has none.
        public let color: String?

        /// The id the category has in another system, or `nil` when it has none.
        public let externalID: String?

        /// When the category was made.
        public let createdAt: Date

        /// When the category was last changed.
        public let updatedAt: Date

        /// The address of the category in the API.
        public let uri: URL
    }
}
