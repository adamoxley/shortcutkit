import Foundation

/// A team: a group of members who own stories.
public enum Team {
    /// The identifier of a team. The API's team ids are UUIDs.
    public typealias ID = Identifier<Team, UUID>

    /// A short form of a team, which other resources embed, such as an epic's teams.
    ///
    /// Every property is required, so a slim team that leaves one out fails to decode, and so does the item that holds
    /// it.
    @Entity(Team.Field.self)
    public struct Slim: Hashable {
        /// The team's identifier.
        public let id: Team.ID

        /// The team's name.
        public let name: String

        /// The address of the team's page on the web.
        public let appURL: URL

        /// The address of the team in the API.
        public let uri: URL

        public init(id: Team.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }
    }
}
