import Foundation

/// A custom field. Its models nest here, and `CustomField.ID` identifies one.
public enum CustomField {
    /// The identifier of a custom field. The API's custom field ids are UUIDs.
    public typealias ID = Identifier<CustomField, UUID>

    /// The API's `CustomFieldSlim`.
    ///
    /// Other resources embed it, such as a custom field value's field.
    ///
    /// The V4 spec requires every one of these on `CustomFieldSlim`, so they are read strictly. A slim custom field that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The custom field's identifier.
        public let id: CustomField.ID

        /// The custom field's name.
        public let name: String

        /// The address of the custom field in the API.
        public let uri: URL

        public init(id: CustomField.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(CustomField.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
