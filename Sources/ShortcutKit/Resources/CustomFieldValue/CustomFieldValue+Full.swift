import Foundation

extension CustomFieldValue {
    /// A custom field value with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `color_key` nullable, so it is the only optional property. A response that leaves any other
    /// field out fails to decode.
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

        /// The custom field the value is for.
        public let field: CustomField.Slim

        /// The value's position among the field's values.
        public let position: Int

        /// The value.
        public let value: String
    }
}
