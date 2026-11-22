import Foundation

extension CustomFieldValue {
    /// A custom field value with every field the API describes, none of them optional unless the API allows it to be
    /// missing.
    ///
    /// The V4 spec marks `color_key` nullable, and the API leaves `field` out of a value it returns inside its own
    /// custom field's `values`, so those two are the optional properties. A response that leaves any other field out
    /// fails to decode.
    ///
    /// The request names every field in ``CustomFieldValue/Field``.
    @Entity(CustomFieldValue.Field.self)
    public struct Full: Equatable {
        /// The value's identifier.
        public let id: CustomFieldValue.ID

        /// The value's colour, or `nil` if it has none.
        public let colorKey: ColorKey?

        /// Whether the value can be chosen.
        public let enabled: Bool

        /// The custom field the value is for, or `nil` when the value was read inside its field's own `values`, where the
        /// API leaves it out because the field is the parent.
        @Key(CustomFieldValue.Field.fieldIfPresent)
        public let field: CustomField.Slim?

        /// The value's position among the field's values.
        public let position: Int

        /// The value.
        public let value: String
    }
}
