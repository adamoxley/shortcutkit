import Foundation

extension Objective {
    /// The mutations to make to an objective. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other. A field the API can clear uses
    /// ``NullableMutation``, and any other field uses ``Mutation``, which has no way to clear it. A list of categories,
    /// owners or teams uses ``CollectionMutation``, which can replace the list, add to it and remove from it.
    public struct Update: Sendable {
        /// Archives or unarchives the objective.
        public var archived: Mutation<Bool>

        /// Overrides when the objective counts as completed. Clearing it removes the override.
        public var completedAtOverride: NullableMutation<Date>

        /// The objective's description, up to 100,000 characters.
        public var description: Mutation<String>

        /// The objective's name, 1 to 256 characters.
        public var name: Mutation<String>

        /// Overrides when the objective counts as started. Clearing it removes the override.
        public var startedAtOverride: NullableMutation<Date>

        /// Where the objective is.
        public var state: Mutation<State>

        /// The categories the objective is in.
        public var categoryIDs: CollectionMutation<Category.ID>

        /// The objective's owners.
        public var ownerIDs: CollectionMutation<Member.ID>

        /// The teams the objective belongs to.
        public var teamIDs: CollectionMutation<Team.ID>

        public init(
            archived: Mutation<Bool> = .unchanged,
            completedAtOverride: NullableMutation<Date> = .unchanged,
            description: Mutation<String> = .unchanged,
            name: Mutation<String> = .unchanged,
            startedAtOverride: NullableMutation<Date> = .unchanged,
            state: Mutation<State> = .unchanged,
            categoryIDs: CollectionMutation<Category.ID> = .unchanged,
            ownerIDs: CollectionMutation<Member.ID> = .unchanged,
            teamIDs: CollectionMutation<Team.ID> = .unchanged
        ) {
            self.archived = archived
            self.completedAtOverride = completedAtOverride
            self.description = description
            self.name = name
            self.startedAtOverride = startedAtOverride
            self.state = state
            self.categoryIDs = categoryIDs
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

            return fields
        }

        /// Writes the changed fields under the keys the API uses, and nothing else.
        func write(to body: inout UpdateBody) throws {
            try body.write(archived, as: "archived")
            try body.write(completedAtOverride, as: "completed_at_override")
            try body.write(description, as: "description")
            try body.write(name, as: "name")
            try body.write(startedAtOverride, as: "started_at_override")
            try body.write(state, as: "state")
            try body.write(categoryIDs, as: "category_ids")
            try body.write(ownerIDs, as: "owner_ids")
            try body.write(teamIDs, as: "team_ids")
        }
    }
}
