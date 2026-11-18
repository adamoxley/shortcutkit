import Foundation

/// A team. Its models nest here, and `Team.ID` identifies one.
public enum Team {
    /// The identifier of a team. The API's team ids are UUIDs.
    public typealias ID = Identifier<Team, UUID>

    /// The API's `TeamSlim`: an identifier, a name, and the team's addresses on the web and in the API.
    ///
    /// Other resources embed it, such as an epic's teams.
    ///
    /// The V4 spec requires every one of these on `TeamSlim`, so they are read strictly. A slim team that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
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

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
            case appURL = "app_url"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Team.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
