import Foundation

extension Epic {
    /// The changes to make to an epic. Every field starts as ``Change/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other, so a field the API does not take cannot be sent.
    /// A field the API can clear uses ``NullableChange``, and any other field uses ``Change``, which has no way to
    /// clear it. A list of members, objectives or teams uses ``CollectionChange``, which can replace the list, add to
    /// it and remove from it.
    ///
    /// The API rejects a label key, and the update does not offer one.
    public struct Update: Sendable {
        /// Archives or unarchives the epic.
        public var archived: Change<Bool>

        /// Overrides when the epic counts as completed. Clearing it removes the override.
        public var completedAtOverride: NullableChange<Date>

        /// The date the epic is due. Clearing it removes the deadline.
        public var deadline: NullableChange<Date>

        /// The epic's description, up to 100,000 characters.
        public var description: Change<String>

        /// The epic's workflow state.
        public var state: Change<Epic.State.ID>

        /// An identifier from another system, up to 128 characters.
        public var externalID: Change<String>

        /// The epic's name, 1 to 256 characters.
        public var name: Change<String>

        /// The date the epic is planned to start. Clearing it removes the date.
        public var plannedStartDate: NullableChange<Date>

        /// The member who requested the epic.
        public var requester: Change<Member.ID>

        /// Overrides when the epic counts as started. Clearing it removes the override.
        public var startedAtOverride: NullableChange<Date>

        /// The members following the epic.
        public var followers: CollectionChange<Member.ID>

        /// The objectives the epic belongs to.
        public var objectives: CollectionChange<Objective.ID>

        /// The epic's owners.
        public var owners: CollectionChange<Member.ID>

        /// The teams the epic belongs to.
        public var teams: CollectionChange<Team.ID>

        public init(
            archived: Change<Bool> = .unchanged,
            completedAtOverride: NullableChange<Date> = .unchanged,
            deadline: NullableChange<Date> = .unchanged,
            description: Change<String> = .unchanged,
            state: Change<Epic.State.ID> = .unchanged,
            externalID: Change<String> = .unchanged,
            name: Change<String> = .unchanged,
            plannedStartDate: NullableChange<Date> = .unchanged,
            requester: Change<Member.ID> = .unchanged,
            startedAtOverride: NullableChange<Date> = .unchanged,
            followers: CollectionChange<Member.ID> = .unchanged,
            objectives: CollectionChange<Objective.ID> = .unchanged,
            owners: CollectionChange<Member.ID> = .unchanged,
            teams: CollectionChange<Team.ID> = .unchanged
        ) {
            self.archived = archived
            self.completedAtOverride = completedAtOverride
            self.deadline = deadline
            self.description = description
            self.state = state
            self.externalID = externalID
            self.name = name
            self.plannedStartDate = plannedStartDate
            self.requester = requester
            self.startedAtOverride = startedAtOverride
            self.followers = followers
            self.objectives = objectives
            self.owners = owners
            self.teams = teams
        }

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...256).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 256 characters"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            if case .set(let externalID) = externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "external_id", reason: "must be at most 128 characters"))
            }

            return fields
        }

        /// Writes the changed fields under the keys the API uses, and nothing else.
        func write(to body: inout UpdateBody) throws {
            try body.write(archived, as: "archived")
            try body.write(completedAtOverride, as: "completed_at_override")
            try body.write(deadline, as: "deadline")
            try body.write(description, as: "description")
            try body.write(state, as: "epic_state_id")
            try body.write(externalID, as: "external_id")
            try body.write(name, as: "name")
            try body.write(plannedStartDate, as: "planned_start_date")
            try body.write(requester, as: "requested_by_id")
            try body.write(startedAtOverride, as: "started_at_override")
            try body.write(followers, as: "follower_ids")
            try body.write(objectives, as: "objective_ids")
            try body.write(owners, as: "owner_ids")
            try body.write(teams, as: "team_ids")
        }
    }
}
