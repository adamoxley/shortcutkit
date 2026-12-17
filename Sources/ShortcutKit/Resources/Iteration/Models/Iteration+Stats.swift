import Foundation

extension Iteration {
    /// An iteration's counts and points, by workflow state. Archived stories are not counted.
    ///
    /// The route takes no `fields`, so the answer is always every property, and the API sends all of them.
    ///
    /// ```swift
    /// let stats = try await client.iterations(id).stats()
    /// ```
    public struct Stats: Equatable, Sendable, Decodable {
        /// How many stories are in the backlog.
        public let numStoriesBacklog: Int

        /// How many stories are unstarted.
        public let numStoriesUnstarted: Int

        /// How many stories are started.
        public let numStoriesStarted: Int

        /// How many stories are done.
        public let numStoriesDone: Int

        /// How many stories have no estimate.
        public let numStoriesUnestimated: Int

        /// The points of the stories in the backlog.
        public let numPointsBacklog: Int

        /// The points of the unstarted stories.
        public let numPointsUnstarted: Int

        /// The points of the started stories.
        public let numPointsStarted: Int

        /// The points of the done stories.
        public let numPointsDone: Int

        /// The points of every story.
        public let numPoints: Int

        /// How many documents relate to the iteration.
        public let numRelatedDocuments: Int

        private enum CodingKeys: String, CodingKey {
            case numStoriesBacklog = "num_stories_backlog"
            case numStoriesUnstarted = "num_stories_unstarted"
            case numStoriesStarted = "num_stories_started"
            case numStoriesDone = "num_stories_done"
            case numStoriesUnestimated = "num_stories_unestimated"
            case numPointsBacklog = "num_points_backlog"
            case numPointsUnstarted = "num_points_unstarted"
            case numPointsStarted = "num_points_started"
            case numPointsDone = "num_points_done"
            case numPoints = "num_points"
            case numRelatedDocuments = "num_related_documents"
        }
    }
}
