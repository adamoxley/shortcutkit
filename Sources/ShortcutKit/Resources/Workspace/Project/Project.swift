import Foundation

/// A project. Its models nest here, and `Project.ID` identifies one.
public enum Project {
    /// The identifier of a project. The API's project ids are 64-bit integers.
    public typealias ID = Identifier<Project, Int>

    /// The API's `ProjectSlim`.
    ///
    /// Other resources embed it, such as a story's project.
    ///
    /// The V4 spec requires every one of these on `ProjectSlim`, so they are read strictly. A slim project that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The project's identifier.
        public let id: Project.ID

        /// The project's name.
        public let name: String

        /// The address of the project's page on the web.
        public let appURL: URL

        /// The address of the project in the API.
        public let uri: URL

        public init(id: Project.ID, name: String, appURL: URL, uri: URL) {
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

            id = try container.decode(Project.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
