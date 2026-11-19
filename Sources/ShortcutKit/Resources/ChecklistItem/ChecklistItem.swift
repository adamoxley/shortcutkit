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
    @Entity(ChecklistItem.Field.self)
    public struct Slim: Hashable {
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
    }
}
