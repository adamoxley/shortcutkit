import Foundation

extension CustomField {
    /// A custom field to create. The API needs a name and at least one value; everything else is optional, and a field
    /// left `nil` is left out of the request.
    ///
    /// ```swift
    /// let field = try await client.customFields.create(
    ///     .init(name: "Priority", values: [.init(value: "Urgent", colorKey: .red), .init(value: "Normal")]))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other. The API answers 422 when two values are the same,
    /// and 403 when the workspace has reached the number of custom fields its plan allows. It refuses a name that holds
    /// HTML or a web address, answering 400.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The custom field's name, 1 to 63 characters.
        public var name: String

        /// The custom field's values, 1 to 100 of them.
        public var values: [Value]

        /// The custom field's description, up to 1,024 characters.
        public var description: String?

        /// Whether the custom field is enabled. The API's default is enabled.
        public var enabled: Bool?

        /// The identifier of the custom field's icon set, 1 to 63 characters.
        public var iconSetIdentifier: String?

        /// One enum value of a new custom field.
        public struct Value: Encodable, Sendable {
            /// The value's text, 1 to 63 characters.
            public var value: String

            /// The value's color.
            public var colorKey: CustomFieldValue.ColorKey?

            /// Whether the value is enabled. The API's default is enabled.
            public var enabled: Bool?

            public init(value: String, colorKey: CustomFieldValue.ColorKey? = nil, enabled: Bool? = nil) {
                self.value = value
                self.colorKey = colorKey
                self.enabled = enabled
            }

            private enum CodingKeys: String, CodingKey {
                case value
                case colorKey = "color_key"
                case enabled
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(value, forKey: .value)
                try container.encodeIfPresent(colorKey, forKey: .colorKey)
                try container.encodeIfPresent(enabled, forKey: .enabled)
            }
        }

        /// The fields whose value is outside the API's limits, so the custom field is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...63).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 63 characters"))
            }

            if !(1...100).contains(values.count) {
                fields.append(.init(name: "values", reason: "must be 1 to 100 values"))
            }

            if values.contains(where: { !(1...63).contains($0.value.unicodeScalars.count) }) {
                fields.append(.init(name: "values", reason: "each value must be 1 to 63 characters"))
            }

            if let description, description.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "description", reason: "must be at most 1,024 characters"))
            }

            if let iconSetIdentifier, !(1...63).contains(iconSetIdentifier.unicodeScalars.count) {
                fields.append(.init(name: "icon_set_identifier", reason: "must be 1 to 63 characters"))
            }

            return fields
        }
    }
}
