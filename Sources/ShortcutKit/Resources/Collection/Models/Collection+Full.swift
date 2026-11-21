import Foundation

extension Collection {
    /// A collection with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The spec does not mark `parent_collection` nullable, but a top-level collection has no parent, so it is optional
    /// here. A response that leaves any other field out fails to decode.
    ///
    /// The request names every field in ``Collection/Field``.
    @Entity(Collection.Field.self)
    public struct Full: Equatable {
        /// The collection's identifier.
        public let id: Collection.ID

        /// The collection's name.
        public let name: String

        /// Whether the collection is archived.
        public let archived: Bool

        /// Whether the current member has favorited the collection.
        public let favorited: Bool

        /// The collection this one is nested under, or `nil` for a top-level collection.
        public let parentCollection: Collection.Slim?

        /// When the collection was made.
        public let createdAt: Date

        /// The address of the collection in the API.
        public let uri: URL
    }
}
