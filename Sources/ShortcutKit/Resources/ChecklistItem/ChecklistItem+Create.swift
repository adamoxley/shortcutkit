extension ChecklistItem {
    /// A checklist item to add to a story, as it is created or afterwards. The API takes the item's text, and
    /// optionally whether it is done, an identifier from another system, and where it goes in the checklist.
    ///
    /// ```swift
    /// let item = try await client.stories(id).checklistItems.create(.init(description: "Write the tests"))
    /// ```
    @CreateFields
    public struct Create: Encodable, Sendable, Equatable {
        /// The item's text, 1 to 2,048 characters.
        public var description: String

        /// Whether the item is done. The API's default, not done, applies when `nil`.
        public var completed: Bool?

        /// An identifier from another system, up to 128 characters.
        public var externalID: String?

        /// Where the item goes in the checklist. The API's default applies when `nil`.
        public var setPosition: Position?

        /// The fields whose value is outside a limit the API states. The names are prefixed when the item is part of a
        /// larger request, such as `checklist_items[0].description`.
        func violations(prefix: String? = nil) -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []
            let name = { (field: String) in prefix.map { "\($0).\(field)" } ?? field }

            if !(1...2048).contains(description.unicodeScalars.count) {
                fields.append(.init(name: name("description"), reason: "must be 1 to 2,048 characters"))
            }

            if let externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: name("external_id"), reason: "must be at most 128 characters"))
            }

            return fields
        }
    }
}
