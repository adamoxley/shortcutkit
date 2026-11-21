import Foundation

extension Category {
    /// A category to create. The API needs a name; everything else is optional, and a field left `nil` is left out of
    /// the request.
    ///
    /// ```swift
    /// let category = try await client.categories.create(.init(name: "Growth", color: "#6515dd"))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The category's name, 1 to 128 characters.
        public var name: String

        /// The category's color as a hex code such as `#6515dd`.
        public var color: String?

        /// The id the category has in another system, 1 to 128 characters.
        public var externalID: String?

        /// The fields whose value breaks a limit the spec states, so the category is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...128).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 128 characters"))
            }

            if let color, !Category.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if let externalID, !(1...128).contains(externalID.unicodeScalars.count) {
                fields.append(.init(name: "external_id", reason: "must be 1 to 128 characters"))
            }

            return fields
        }
    }

    /// Whether `value` is a `#` and six hex digits, which is what the API accepts for a category's color.
    static func isHexColor(_ value: String) -> Bool {
        value.wholeMatch(of: /#[a-fA-F0-9]{6}/) != nil
    }
}
