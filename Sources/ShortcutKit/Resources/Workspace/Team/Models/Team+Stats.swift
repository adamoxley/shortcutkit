import Foundation

extension Team {
    /// A team's counts of stories by workflow state, and of its started epics. Archived stories and epics are not
    /// counted.
    ///
    /// The route takes no `fields`, so the answer is always every property, and the API sends all of them.
    ///
    /// ```swift
    /// let stats = try await client.teams(id).stats()
    /// ```
    public struct Stats: Equatable, Sendable, Decodable {
        /// How many stories the team has.
        public let numStories: Int

        /// How many of them are in the backlog.
        public let numStoriesBacklog: Int

        /// How many of them are started.
        public let numStoriesStarted: Int

        /// How many epics the team has started.
        public let numEpicsStarted: Int

        private enum CodingKeys: String, CodingKey {
            case numStories = "num_stories"
            case numStoriesBacklog = "num_stories_backlog"
            case numStoriesStarted = "num_stories_started"
            case numEpicsStarted = "num_epics_started"
        }
    }
}
