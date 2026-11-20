import Foundation

extension Label {
    /// A label to create. The API needs a name; everything else is optional, and a field left `nil` is left out of the
    /// request.
    ///
    /// ```swift
    /// let label = try await client.labels.create(.init(name: "design", color: "#6515dd"))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The label's name, 1 to 128 characters.
        public var name: String

        /// The label's color as a hex code such as `#6515dd`.
        public var color: String?

        /// The label's description, up to 1,024 characters.
        public var description: String?

        /// The id the label has in another system, 1 to 128 characters.
        public var externalID: String?

        /// The fields whose value breaks a limit the spec states, so the label is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...128).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 128 characters"))
            }

            if let color, !Label.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if let description, description.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "description", reason: "must be at most 1,024 characters"))
            }

            if let externalID, !(1...128).contains(externalID.unicodeScalars.count) {
                fields.append(.init(name: "external_id", reason: "must be 1 to 128 characters"))
            }

            return fields
        }
    }

    /// Whether `value` is a `#` and six hex digits, which is what the API accepts for a label's color.
    static func isHexColor(_ value: String) -> Bool {
        value.wholeMatch(of: /#[a-fA-F0-9]{6}/) != nil
    }
}
