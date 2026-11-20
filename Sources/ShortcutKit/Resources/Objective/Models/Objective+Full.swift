import Foundation

extension Objective {
    /// An objective with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks four fields nullable, so those are the only optional properties: `completedAt`,
    /// `completedAtOverride`, `startedAt` and `startedAtOverride`. A response that leaves any other field out fails to
    /// decode.
    ///
    /// The request names every field in ``Objective/Field``, so the API leaves out any field that is not in it, such
    /// as `entity_type`. The embedded lists hold the first few items only: read a list's total for the count.
    @Entity(Objective.Field.self)
    public struct Full: Equatable {
        /// The objective's identifier.
        public let id: Objective.ID

        /// The objective's name.
        public let name: String

        /// The objective's description.
        public let description: String

        /// Where the objective is.
        public let state: State

        /// Whether the objective is archived.
        public let archived: Bool

        /// Whether the objective has been started.
        public let started: Bool

        /// When the objective was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// When the objective is overridden to have started, or `nil` when it is not.
        public let startedAtOverride: Date?

        /// Whether the objective is completed.
        public let completed: Bool

        /// When the objective was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// When the objective is overridden to have completed, or `nil` when it is not.
        public let completedAtOverride: Date?

        /// When the objective was created.
        public let createdAt: Date

        /// When the objective last changed.
        public let updatedAt: Date

        /// The address of the objective's page on the web.
        public let appURL: URL

        /// The address of the objective in the API.
        public let uri: URL

        /// The categories the objective is in.
        public let categories: [Category.Slim]

        /// The objective's epics.
        public let epics: EmbeddedList<Epic.Slim>

        /// The objective's health updates.
        public let healths: EmbeddedList<Epic.Health.Slim>

        /// The objective's key results.
        public let keyResults: EmbeddedList<KeyResult.Slim>

        /// The objective's owners.
        public let owners: EmbeddedList<Member.Slim>

        /// The teams the objective belongs to.
        public let teams: EmbeddedList<Team.Slim>
    }
}
