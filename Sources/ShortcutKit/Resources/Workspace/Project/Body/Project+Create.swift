import Foundation

extension Project {
    /// A project to create. The API needs a name; everything else is optional, and a field left `nil` is left out of
    /// the request.
    ///
    /// ```swift
    /// let project = try await client.projects.create(.init(name: "Billing", abbreviation: "BIL"))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The project's name, 1 to 2,048 characters.
        public var name: String

        /// The project's abbreviation, up to 63 characters. The API asks for three at most.
        public var abbreviation: String?

        /// The project's color as a hex code such as `#6515dd`.
        public var color: String?

        /// The project's description, up to 100,000 characters.
        public var description: String?

        /// The id the project has in another system, up to 128 characters.
        public var externalID: String?

        /// The members to add as followers.
        public var followerIDs: [Member.ID]?

        /// The number of weeks in each iteration.
        public var iterationLength: Int?

        /// When the project was started.
        public var startTime: Date?

        /// The workflow the project uses. The workspace's default applies when `nil`.
        public var workflowID: Workflow.ID?

        /// The fields whose value breaks a limit the spec states, so the project is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...2_048).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 2,048 characters"))
            }

            if let abbreviation, abbreviation.unicodeScalars.count > 63 {
                fields.append(.init(name: "abbreviation", reason: "must be at most 63 characters"))
            }

            if let color, !Project.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if let description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            if let externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "external_id", reason: "must be at most 128 characters"))
            }

            return fields
        }
    }

    /// Whether `value` is a `#` and six hex digits, which is what the API accepts for a project's color.
    static func isHexColor(_ value: String) -> Bool {
        value.wholeMatch(of: /#[a-fA-F0-9]{6}/) != nil
    }
}
