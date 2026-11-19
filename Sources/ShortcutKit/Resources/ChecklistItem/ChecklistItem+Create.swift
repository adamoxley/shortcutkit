extension ChecklistItem {
    /// A checklist item to add to a story as it is created. The API takes the item's text, and optionally whether it
    /// is done, an identifier from another system, and where it goes in the checklist.
    public struct Create: Encodable, Sendable, Equatable {
        /// The item's text, 1 to 2,048 characters.
        public var description: String

        /// Whether the item is done. The API's default, not done, applies when `nil`.
        public var completed: Bool?

        /// An identifier from another system, up to 128 characters.
        public var externalID: String?

        /// Where the item goes in the checklist. The API's default applies when `nil`.
        public var setPosition: Position?

        public init(
            description: String,
            completed: Bool? = nil,
            externalID: String? = nil,
            setPosition: Position? = nil
        ) {
            self.description = description
            self.completed = completed
            self.externalID = externalID
            self.setPosition = setPosition
        }

        private enum CodingKeys: String, CodingKey {
            case description, completed
            case externalID = "external_id"
            case setPosition = "set_position"
        }

        /// The fields whose value breaks a limit the spec states.
        func violations(prefix: String) -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...2048).contains(description.unicodeScalars.count) {
                fields.append(.init(name: "\(prefix).description", reason: "must be 1 to 2,048 characters"))
            }

            if let externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "\(prefix).external_id", reason: "must be at most 128 characters"))
            }

            return fields
        }
    }
}
