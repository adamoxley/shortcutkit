import Foundation

extension Project {
    /// A project with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `abbreviation`, `color`, `days_to_thermometer`, `description`, `external_id` and
    /// `start_time` nullable, so they are the only optional properties. A response that leaves any other field out
    /// fails to decode. The embedded lists hold the first few items only: read a list's total for the count, or list
    /// them with ``Projects/ByID/followers`` and ``Projects/ByID/stories``.
    ///
    /// The request names every field in ``Project/Field``.
    @Entity(Project.Field.self)
    public struct Full: Equatable {
        /// The project's identifier.
        public let id: Project.ID

        /// The project's name.
        public let name: String

        /// The project's description, or `nil` when it has none.
        public let description: String?

        /// The project's abbreviation, or `nil` when it has none.
        public let abbreviation: String?

        /// Whether the project is archived.
        public let archived: Bool

        /// The project's color as a hex code such as `#6515dd`, or `nil` when it has none.
        public let color: String?

        /// The id the project has in another system, or `nil` when it has none.
        public let externalID: String?

        /// The number of weeks in each of the project's iterations.
        public let iterationLength: Int

        /// Whether the project shows a thermometer.
        public let showThermometer: Bool

        /// The days before the thermometer is shown, or `nil` when not set.
        public let daysToThermometer: Int?

        /// When the project was started, or `nil` when it has not been.
        public let startTime: Date?

        /// The workflow the project uses, or `nil` when it has none.
        public let workflow: Workflow.Slim?

        /// When the project was made.
        public let createdAt: Date

        /// When the project was last changed.
        public let updatedAt: Date

        /// The address of the project's page on the web.
        public let appURL: URL

        /// The address of the project in the API.
        public let uri: URL

        /// The members who follow the project.
        public let followers: EmbeddedList<Member.Slim>

        /// The stories in the project.
        public let stories: EmbeddedList<Story.Slim>
    }
}
