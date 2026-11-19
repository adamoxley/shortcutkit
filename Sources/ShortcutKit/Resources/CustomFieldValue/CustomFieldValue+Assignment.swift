extension CustomFieldValue {
    /// A value to give a custom field on a story: the field, and the value to set it to.
    public struct Assignment: Encodable, Sendable, Hashable {
        /// The custom field.
        public var field: CustomField.ID

        /// The value, one of the field's own values.
        public var value: CustomFieldValue.ID

        public init(field: CustomField.ID, value: CustomFieldValue.ID) {
            self.field = field
            self.value = value
        }

        private enum CodingKeys: String, CodingKey {
            case field = "field_id"
            case value = "value_id"
        }
    }
}
