import Foundation

/// A category, which groups objectives.
public enum Category {
    /// The identifier of a category. The API's category ids are 64-bit integers.
    public typealias ID = Identifier<Category, Int>

    /// A short form of a category, which other resources embed, such as an objective's categories.
    ///
    /// Every property is required, so a slim category that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(Category.Field.self)
    public struct Slim: Hashable {
        /// The category's identifier.
        public let id: Category.ID

        /// The category's name.
        public let name: String

        /// The address of the category in the API.
        public let uri: URL

        public init(id: Category.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
