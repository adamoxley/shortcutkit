import Foundation

extension Objective {
    /// An objective to create. The API needs a name; everything else is optional, and a field left `nil` is left out
    /// of the request.
    ///
    /// ```swift
    /// let objective = try await client.objectives.create(.init(name: "Grow activation", state: .inProgress))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    public struct Create: Encodable, Sendable {
        /// The objective's name, 1 to 256 characters.
        public var name: String

        /// The categories the objective is in.
        public var categoryIDs: [Category.ID]?

        /// Overrides when the objective counts as completed.
        public var completedAtOverride: Date?

        /// The objective's description, up to 100,000 characters.
        public var description: String?

        /// The objective's owners.
        public var ownerIDs: [Member.ID]?

        /// Overrides when the objective counts as started.
        public var startedAtOverride: Date?

        /// Where the objective starts. The API's default applies when `nil`.
        public var state: State?

        /// The teams the objective belongs to.
        public var teamIDs: [Team.ID]?

        public init(
            name: String,
            categoryIDs: [Category.ID]? = nil,
            completedAtOverride: Date? = nil,
            description: String? = nil,
            ownerIDs: [Member.ID]? = nil,
            startedAtOverride: Date? = nil,
            state: State? = nil,
            teamIDs: [Team.ID]? = nil
        ) {
            self.name = name
            self.categoryIDs = categoryIDs
            self.completedAtOverride = completedAtOverride
            self.description = description
            self.ownerIDs = ownerIDs
            self.startedAtOverride = startedAtOverride
            self.state = state
            self.teamIDs = teamIDs
        }

        private enum CodingKeys: String, CodingKey {
            case name, description, state
            case categoryIDs = "category_ids"
            case completedAtOverride = "completed_at_override"
            case ownerIDs = "owner_ids"
            case startedAtOverride = "started_at_override"
            case teamIDs = "team_ids"
        }

        /// The fields whose value breaks a limit the spec states, so the objective is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...256).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 256 characters"))
            }

            if let description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            return fields
        }
    }
}
