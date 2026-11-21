import Foundation

extension Doc {
    /// A doc's own fields, without its content or embedded lists. It is what the doc routes return by default.
    ///
    /// The spec has no slim form of a doc, so this stands in for one. The V4 spec marks none of these fields nullable.
    @Entity(Doc.Field.self)
    public struct Summary: Hashable {
        /// The doc's identifier.
        public let id: Doc.ID

        /// The doc's title.
        public let title: String

        /// Whether the doc is archived.
        public let archived: Bool

        /// When the doc was made.
        public let createdAt: Date

        /// When the doc was last changed.
        public let updatedAt: Date

        /// The address of the doc in the API.
        public let uri: URL
    }
}
