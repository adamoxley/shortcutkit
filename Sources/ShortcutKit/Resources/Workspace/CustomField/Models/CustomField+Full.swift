import Foundation

extension CustomField {
    /// A custom field with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `canonical_name`, `description`, `icon_set_identifier`, `position`, `story_types` and `values`
    /// nullable, so they are the only optional properties. A response that leaves any other field out fails to decode.
    ///
    /// The request names every field in ``CustomField/Field``.
    @Entity(CustomField.Field.self)
    public struct Full: Equatable {
        /// The custom field's identifier.
        public let id: CustomField.ID

        /// The custom field's name.
        public let name: String

        /// The custom field's description, or `nil` when it has none.
        public let description: String?

        /// The name of a custom field Shortcut defines, or `nil` for one that is not.
        public let canonicalName: String?

        /// Whether the custom field is enabled for the workspace.
        public let enabled: Bool

        /// The type of the custom field, such as `enum`. The spec gives no list of values.
        public let fieldType: String

        /// Whether the custom field has a fixed position.
        public let fixedPosition: Bool

        /// The identifier of the icon set the custom field uses, or `nil` when it has none.
        public let iconSetIdentifier: String?

        /// The custom field's display position, or `nil` when it has none.
        public let position: Int?

        /// The story types the custom field is restricted to, or `nil` when it applies to every type.
        public let storyTypes: [Story.Kind]?

        /// The custom field's values in order, or `nil` for a field that has none.
        public let values: [CustomFieldValue.Full]?

        /// When the custom field was made.
        public let createdAt: Date

        /// When the custom field was last changed.
        public let updatedAt: Date

        /// The address of the custom field in the API.
        public let uri: URL
    }
}
