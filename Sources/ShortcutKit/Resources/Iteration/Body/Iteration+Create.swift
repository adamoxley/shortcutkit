import Foundation

extension Iteration {
    /// An iteration to create. The API needs a name and the days it starts and ends; everything else is optional, and
    /// a field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let iteration = try await client.iterations.create(
    ///     .init(
    ///         name: "Sprint 12", startDate: .init(year: 2026, month: 11, day: 2),
    ///         endDate: .init(year: 2026, month: 11, day: 15)))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The iteration's name, 1 to 256 characters.
        public var name: String

        /// The day the iteration starts.
        public var startDate: CalendarDay

        /// The day the iteration ends.
        public var endDate: CalendarDay

        /// The iteration's description, up to 100,000 characters.
        public var description: String?

        /// The members following the iteration.
        public var followerIDs: [Member.ID]?

        /// The teams the iteration belongs to.
        public var teamIDs: [Team.ID]?

        /// The fields whose value is outside the API's limits, so the iteration is rejected before it is sent.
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
