import Foundation

/// A story. Its models nest here, and `Story.ID` identifies one.
public enum Story {
    /// The identifier of a story. The API's story ids are 64-bit integers.
    public typealias ID = Identifier<Story, Int>

    /// The API's `StorySlim`: an identifier, a name, and the story's addresses on the web and in the API.
    ///
    /// Other resources embed it, such as the stories in an epic.
    ///
    /// The V4 spec requires every one of these on `StorySlim`, so they are read strictly. A slim story that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The story's identifier.
        public let id: Story.ID

        /// The story's name.
        public let name: String

        /// The address of the story's page on the web.
        public let appURL: URL

        /// The address of the story in the API.
        public let uri: URL

        public init(id: Story.ID, name: String, appURL: URL, uri: URL) {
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

            id = try container.decode(Story.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
