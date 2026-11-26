import Foundation

/// A value a custom field can take, such as a priority of High. A story holds one per custom field.
public enum CustomFieldValue {
    /// The identifier of a custom field value. The API's custom field value ids are UUIDs.
    public typealias ID = Identifier<CustomFieldValue, UUID>

    /// A short form of a custom field value, which other resources embed, such as a story's custom field values.
    ///
    /// Every property is required, so a slim custom field value that leaves one out fails to decode, and so does the
    /// item that holds it.
    @Entity(CustomFieldValue.Field.self)
    public struct Slim: Hashable {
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
    }
}
