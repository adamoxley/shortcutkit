import Foundation

/// A category. Its models nest here, and `Category.ID` identifies one.
public enum Category {
    /// The identifier of a category. The API's category ids are 64-bit integers.
    public typealias ID = Identifier<Category, Int>

    /// The API's `CategorySlim`: an identifier, a name, and the category's address in the API.
    ///
    /// Other resources embed it, such as an objective's categories.
    ///
    /// The V4 spec requires every one of these on `CategorySlim`, so they are read strictly. A slim category that
    /// leaves one out fails to decode, and so does the item that holds it.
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
