import Foundation

extension Epic {
    /// An epic to create. The API needs a name; everything else is optional, and a field left `nil` is left out of the
    /// request.
    ///
    /// ```swift
    /// let epic = try await client.epics.create(.init(name: "Launch the new onboarding", ownerIDs: [owner]))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other. The spec documents no label fields here, so create
    /// offers none.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The epic's name, 1 to 256 characters.
        public var name: String

        /// Overrides when the epic counts as completed.
        public var completedAtOverride: Date?

        /// The date the epic is due.
        public var deadline: Date?

        /// The epic's description, up to 100,000 characters.
        public var description: String?

        /// The epic's workflow state. The workspace's first state applies when `nil`.
        public var epicStateID: Epic.State.ID?

        /// An identifier from another system, up to 128 characters.
        public var externalID: String?

        /// The members following the epic.
        public var followerIDs: [Member.ID]?

        /// The objectives the epic belongs to.
        public var objectiveIDs: [Objective.ID]?

        /// The epic's owners.
        public var ownerIDs: [Member.ID]?

        /// The date the epic is planned to start.
        public var plannedStartDate: Date?

        /// The member who requested the epic. The token's member applies when `nil`.
        public var requestedByID: Member.ID?

        /// Overrides when the epic counts as started.
        public var startedAtOverride: Date?

        /// The teams the epic belongs to.
        public var teamIDs: [Team.ID]?

        /// The fields whose value breaks a limit the spec states, so the epic is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...256).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 256 characters"))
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
}
