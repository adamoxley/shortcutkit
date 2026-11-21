import Foundation

extension CustomField {
    /// The mutations to make to a custom field. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other. The values can be replaced as a whole, which
    /// deletes every existing value not in the list, or added to and removed from.
    ///
    /// ```swift
    /// let update = CustomField.Update(valuesAdd: .set([.init(value: "Urgent", colorKey: .red)]))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// Moves the custom field to after another.
        public var afterID: Mutation<CustomField.ID>

        /// Moves the custom field to before another.
        public var beforeID: Mutation<CustomField.ID>

        /// The custom field's description, up to 1,024 characters.
        public var description: Mutation<String>

        /// Enables or disables the custom field.
        public var enabled: Mutation<Bool>

        /// The identifier of the custom field's icon set, 1 to 63 characters.
        public var iconSetIdentifier: Mutation<String>

        /// The custom field's name, 1 to 63 characters.
        public var name: Mutation<String>

        /// The custom field's values, replaced as a whole. A value with an `id` updates that value, one without adds a
        /// new value, and any existing value left out is deleted.
        public var values: Mutation<[Value]>

        /// Values to add. Existing values are unchanged.
        public var valuesAdd: Mutation<[Value]>

        /// The values to remove, by identifier.
        public var valuesRemove: Mutation<[CustomFieldValue.ID]>

        /// One enum value of a custom field, as the API takes it in an update.
        public struct Value: Encodable, Sendable {
            /// The value to update. Leave it `nil` to add a new value.
            public var id: CustomFieldValue.ID?

            /// The value's text, 1 to 63 characters.
            public var value: String

            /// Whether the value is enabled.
            public var enabled: Bool?

            /// The value's color.
            public var colorKey: CustomFieldValue.ColorKey?

            public init(
                id: CustomFieldValue.ID? = nil, value: String, enabled: Bool? = nil,
                colorKey: CustomFieldValue.ColorKey? = nil
            ) {
                self.id = id
                self.value = value
                self.enabled = enabled
                self.colorKey = colorKey
            }

            private enum CodingKeys: String, CodingKey {
                case id
                case value
                case enabled
                case colorKey = "color_key"
            }

            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encodeIfPresent(id, forKey: .id)
                try container.encode(value, forKey: .value)
                try container.encodeIfPresent(enabled, forKey: .enabled)
                try container.encodeIfPresent(colorKey, forKey: .colorKey)
            }
        }

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...63).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 63 characters"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "description", reason: "must be at most 1,024 characters"))
            }

            if case .set(let identifier) = iconSetIdentifier, !(1...63).contains(identifier.unicodeScalars.count) {
                fields.append(.init(name: "icon_set_identifier", reason: "must be 1 to 63 characters"))
            }

            for (key, mutation) in [("values", values), ("values_add", valuesAdd)] {
                if case .set(let list) = mutation,
                    list.contains(where: { !(1...63).contains($0.value.unicodeScalars.count) })
                {
                    fields.append(.init(name: key, reason: "each value must be 1 to 63 characters"))
                }
            }

            return fields
        }
    }
}
