import Foundation

extension Label {
    /// A label with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `color` and `external_id` nullable, so they are the only optional properties. A response that
    /// leaves any other field out fails to decode. The embedded lists hold the first few items only: read a list's
    /// total for the count.
    ///
    /// The request names every field in ``Label/Field``.
    @Entity(Label.Field.self)
    public struct Full: Equatable {
        /// The label's identifier.
        public let id: Label.ID

        /// The label's name.
        public let name: String

        /// The label's description.
        public let description: String

        /// The label's color as a hex code such as `#6515dd`, or `nil` when it has none.
        public let color: String?

        /// Whether the label is archived.
        public let archived: Bool

        /// When the label was made.
        public let createdAt: Date

        /// When the label was last changed.
        public let updatedAt: Date

        /// The address of the label's page on the web.
        public let appURL: URL

        /// The address of the label in the API.
        public let uri: URL

        /// The id the label has in another system, or `nil` when it has none.
        public let externalID: String?

        /// The epics with the label.
        public let epics: EmbeddedList<Epic.Slim>

        /// The stories with the label.
        public let stories: EmbeddedList<Story.Slim>
    }
}
