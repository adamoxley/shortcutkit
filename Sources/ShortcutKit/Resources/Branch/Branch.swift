import Foundation

/// A branch. Its models nest here, and `Branch.ID` identifies one.
public enum Branch {
    /// The identifier of a branch. The API's branch ids are 64-bit integers.
    public typealias ID = Identifier<Branch, Int>

    /// The API's `BranchSlim`.
    ///
    /// Other resources embed it, such as a story's branches.
    ///
    /// The V4 spec requires every one of these on `BranchSlim`, so they are read strictly. A slim branch that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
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

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Branch.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
