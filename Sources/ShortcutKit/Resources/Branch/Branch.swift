import Foundation

/// A git branch in a connected repository, which Shortcut links to the stories it was made for.
public enum Branch {
    /// The identifier of a branch. The API's branch ids are 64-bit integers.
    public typealias ID = Identifier<Branch, Int>

    /// A short form of a branch, which other resources embed, such as a story's branches.
    ///
    /// Every property is required, so a slim branch that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(Branch.Field.self)
    public struct Slim: Hashable {
        /// The branch's identifier.
        public let id: Branch.ID

        /// The branch's name.
        public let name: String

        /// The address of the branch in the API.
        public let uri: URL

        public init(id: Branch.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
