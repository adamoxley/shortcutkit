import Foundation

extension Epic {
    /// An epic's counts and points, by workflow state, with its average cycle and lead time.
    ///
    /// The stories are counted by the kind of state they are in: backlog, unstarted, started and done. The route takes no
    /// `fields`, so the answer is always every property.
    ///
    /// ```swift
    /// let stats = try await client.epics(id).stats()
    /// let progress = Double(stats.numStoriesDone) / Double(max(stats.numStoriesTotal, 1))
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

        /// How many stories the epic has.
        public let numStoriesTotal: Int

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

        /// How many documents relate to the epic.
        public let numRelatedDocuments: Int

        /// The average cycle time of the epic's done stories, or `nil` when none is done.
        public let averageCycleTime: Duration?

        /// The average lead time of the epic's done stories, or `nil` when none is done.
        public let averageLeadTime: Duration?

        /// When a story in the epic was last updated, or `nil` when the epic has no stories.
        public let lastStoryUpdate: Date?

        private enum CodingKeys: String, CodingKey {
            case numStoriesBacklog = "num_stories_backlog"
            case numStoriesUnstarted = "num_stories_unstarted"
            case numStoriesStarted = "num_stories_started"
            case numStoriesDone = "num_stories_done"
            case numStoriesTotal = "num_stories_total"
            case numStoriesUnestimated = "num_stories_unestimated"
            case numPointsBacklog = "num_points_backlog"
            case numPointsUnstarted = "num_points_unstarted"
            case numPointsStarted = "num_points_started"
            case numPointsDone = "num_points_done"
            case numPoints = "num_points"
            case numRelatedDocuments = "num_related_documents"
            case averageCycleTime = "average_cycle_time"
            case averageLeadTime = "average_lead_time"
            case lastStoryUpdate = "last_story_update"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            numStoriesBacklog = try container.decode(Int.self, forKey: .numStoriesBacklog)
            numStoriesUnstarted = try container.decode(Int.self, forKey: .numStoriesUnstarted)
            numStoriesStarted = try container.decode(Int.self, forKey: .numStoriesStarted)
            numStoriesDone = try container.decode(Int.self, forKey: .numStoriesDone)
            numStoriesTotal = try container.decode(Int.self, forKey: .numStoriesTotal)
            numStoriesUnestimated = try container.decode(Int.self, forKey: .numStoriesUnestimated)
            numPointsBacklog = try container.decode(Int.self, forKey: .numPointsBacklog)
            numPointsUnstarted = try container.decode(Int.self, forKey: .numPointsUnstarted)
            numPointsStarted = try container.decode(Int.self, forKey: .numPointsStarted)
            numPointsDone = try container.decode(Int.self, forKey: .numPointsDone)
            numPoints = try container.decode(Int.self, forKey: .numPoints)
            numRelatedDocuments = try container.decode(Int.self, forKey: .numRelatedDocuments)
            averageCycleTime = try container.decodeIfPresent(Int.self, forKey: .averageCycleTime).map { .seconds($0) }
            averageLeadTime = try container.decodeIfPresent(Int.self, forKey: .averageLeadTime).map { .seconds($0) }
            lastStoryUpdate = try container.decodeIfPresent(Date.self, forKey: .lastStoryUpdate)
        }
    }
}
