import Foundation

extension Iteration {
    /// The mutations to make to an iteration. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other. The API cannot clear any of these, so they use
    /// ``Mutation``. A list of members or teams uses ``CollectionMutation``, which can replace the list, add to it and
    /// remove from it.
    public struct Update: Sendable {
        /// The iteration's description, up to 100,000 characters.
        public var description: Mutation<String>

        /// The day the iteration ends.
        public var endDate: Mutation<CalendarDay>

        /// The iteration's name, 1 to 256 characters.
        public var name: Mutation<String>

        /// The day the iteration starts.
        public var startDate: Mutation<CalendarDay>

        /// The members following the iteration.
        public var followerIDs: CollectionMutation<Member.ID>

        /// The teams the iteration belongs to.
        public var teamIDs: CollectionMutation<Team.ID>

        public init(
            description: Mutation<String> = .unchanged,
            endDate: Mutation<CalendarDay> = .unchanged,
            name: Mutation<String> = .unchanged,
            startDate: Mutation<CalendarDay> = .unchanged,
            followerIDs: CollectionMutation<Member.ID> = .unchanged,
            teamIDs: CollectionMutation<Team.ID> = .unchanged
        ) {
            self.description = description
            self.endDate = endDate
            self.name = name
            self.startDate = startDate
            self.followerIDs = followerIDs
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
            try body.write(description, as: "description")
            try body.write(endDate, as: "end_date")
            try body.write(name, as: "name")
            try body.write(startDate, as: "start_date")
            try body.write(followerIDs, as: "follower_ids")
            try body.write(teamIDs, as: "team_ids")
        }
    }
}
