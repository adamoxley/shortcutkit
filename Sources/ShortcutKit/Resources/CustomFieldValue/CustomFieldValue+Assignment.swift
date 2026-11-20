extension CustomFieldValue {
    /// A value to give a custom field on a story: the field, and the value to set it to.
    @CreateFields
    public struct Assignment: Encodable, Sendable, Hashable {
        /// The custom field.
        @Key("field_id") public var field: CustomField.ID

        /// The value, one of the field's own values.
        @Key("value_id") public var value: CustomFieldValue.ID
    }
}
