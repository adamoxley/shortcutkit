import Foundation

/// A custom field value. Its models nest here, and `CustomFieldValue.ID` identifies one.
public enum CustomFieldValue {
    /// The identifier of a custom field value. The API's custom field value ids are UUIDs.
    public typealias ID = Identifier<CustomFieldValue, UUID>

    /// The API's `CustomFieldValueSlim`.
    ///
    /// Other resources embed it, such as a story's custom field values.
    ///
    /// The V4 spec allows none of these to be null, so they are read strictly. A slim custom field value that leaves
    /// one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The custom field value's identifier.
        public let id: CustomFieldValue.ID

        /// The custom field the value is for.
        public let field: CustomField.Slim

        /// The value.
        public let value: String

        public init(id: CustomFieldValue.ID, field: CustomField.Slim, value: String) {
            self.id = id
            self.field = field
            self.value = value
        }

        private enum CodingKeys: String, CodingKey {
            case id, field, value
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(CustomFieldValue.ID.self, forKey: .id)
            field = try container.decode(CustomField.Slim.self, forKey: .field)
            value = try container.decode(String.self, forKey: .value)
        }
    }
}
