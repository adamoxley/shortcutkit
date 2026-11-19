import Foundation

/// A checklist item. Its models nest here, and `ChecklistItem.ID` identifies one.
public enum ChecklistItem {
    /// The identifier of a checklist item. The API's checklist item ids are 64-bit integers.
    public typealias ID = Identifier<ChecklistItem, Int>

    /// The API's `ChecklistItemSlim`.
    ///
    /// Other resources embed it, such as a story's checklist items.
    ///
    /// The V4 spec requires every one of these on `ChecklistItemSlim`, so they are read strictly. A slim checklist item that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The checklist item's identifier.
        public let id: ChecklistItem.ID

        /// The checklist item's text.
        public let description: String

        /// The address of the checklist item in the API.
        public let uri: URL

        public init(id: ChecklistItem.ID, description: String, uri: URL) {
            self.id = id
            self.description = description
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, description, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(ChecklistItem.ID.self, forKey: .id)
            description = try container.decode(String.self, forKey: .description)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
