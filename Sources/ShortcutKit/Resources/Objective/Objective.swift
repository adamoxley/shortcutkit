import Foundation

/// An objective. Its models nest here, and `Objective.ID` identifies one.
public enum Objective {
    /// The identifier of an objective. The API's objective ids are 64-bit integers.
    public typealias ID = Identifier<Objective, Int>

    /// The API's `ObjectiveSlim`: an identifier, a name, and the objective's addresses on the web and in the API.
    ///
    /// Other resources embed it, such as an epic's objectives.
    ///
    /// The V4 spec requires every one of these on `ObjectiveSlim`, so they are read strictly. A slim objective that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The objective's identifier.
        public let id: Objective.ID

        /// The objective's name.
        public let name: String

        /// The address of the objective's page on the web.
        public let appURL: URL

        /// The address of the objective in the API.
        public let uri: URL

        public init(id: Objective.ID, name: String, appURL: URL, uri: URL) {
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

            id = try container.decode(Objective.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
