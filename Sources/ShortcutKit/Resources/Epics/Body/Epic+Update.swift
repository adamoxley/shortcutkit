import Foundation

extension Epic {
    /// The mutations to make to an epic. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other, so a field the API does not take cannot be sent.
    /// A field the API can clear uses ``NullableMutation``, and any other field uses ``Mutation``, which has no way to
    /// clear it. A list of members, objectives or teams uses ``CollectionMutation``, which can replace the list, add to
    /// it and remove from it.
    ///
    /// The API rejects a label key, and the update does not offer one.
    public struct Update: Sendable {
        /// Archives or unarchives the epic.
        public var archived: Mutation<Bool>

        /// Overrides when the epic counts as completed. Clearing it removes the override.
        public var completedAtOverride: NullableMutation<Date>

        /// The date the epic is due. Clearing it removes the deadline.
        public var deadline: NullableMutation<Date>

        /// The epic's description, up to 100,000 characters.
        public var description: Mutation<String>

        /// The epic's workflow state.
        public var epicStateID: Mutation<Epic.State.ID>

        /// An identifier from another system, up to 128 characters.
        public var externalID: Mutation<String>

        /// The epic's name, 1 to 256 characters.
        public var name: Mutation<String>

        /// The date the epic is planned to start. Clearing it removes the date.
        public var plannedStartDate: NullableMutation<Date>

        /// The member who requested the epic.
        public var requestedByID: Mutation<Member.ID>

        /// Overrides when the epic counts as started. Clearing it removes the override.
        public var startedAtOverride: NullableMutation<Date>

        /// The members following the epic.
        public var followerIDs: CollectionMutation<Member.ID>

        /// The objectives the epic belongs to.
        public var objectiveIDs: CollectionMutation<Objective.ID>

        /// The epic's owners.
        public var ownerIDs: CollectionMutation<Member.ID>

        /// The teams the epic belongs to.
        public var teamIDs: CollectionMutation<Team.ID>

        public init(
            archived: Mutation<Bool> = .unchanged,
            completedAtOverride: NullableMutation<Date> = .unchanged,
            deadline: NullableMutation<Date> = .unchanged,
            description: Mutation<String> = .unchanged,
            epicStateID: Mutation<Epic.State.ID> = .unchanged,
            externalID: Mutation<String> = .unchanged,
            name: Mutation<String> = .unchanged,
            plannedStartDate: NullableMutation<Date> = .unchanged,
            requestedByID: Mutation<Member.ID> = .unchanged,
            startedAtOverride: NullableMutation<Date> = .unchanged,
            followerIDs: CollectionMutation<Member.ID> = .unchanged,
            objectiveIDs: CollectionMutation<Objective.ID> = .unchanged,
            ownerIDs: CollectionMutation<Member.ID> = .unchanged,
            teamIDs: CollectionMutation<Team.ID> = .unchanged
        ) {
            self.archived = archived
            self.completedAtOverride = completedAtOverride
            self.deadline = deadline
            self.description = description
            self.epicStateID = epicStateID
            self.externalID = externalID
            self.name = name
            self.plannedStartDate = plannedStartDate
            self.requestedByID = requestedByID
            self.startedAtOverride = startedAtOverride
            self.followerIDs = followerIDs
            self.objectiveIDs = objectiveIDs
            self.ownerIDs = ownerIDs
            self.teamIDs = teamIDs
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
            try body.write(epicStateID, as: "epic_state_id")
            try body.write(externalID, as: "external_id")
            try body.write(name, as: "name")
            try body.write(plannedStartDate, as: "planned_start_date")
            try body.write(requestedByID, as: "requested_by_id")
            try body.write(startedAtOverride, as: "started_at_override")
            try body.write(followerIDs, as: "follower_ids")
            try body.write(objectiveIDs, as: "objective_ids")
            try body.write(ownerIDs, as: "owner_ids")
            try body.write(teamIDs, as: "team_ids")
        }
    }
}
