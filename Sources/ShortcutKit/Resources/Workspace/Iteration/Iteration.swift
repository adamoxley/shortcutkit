import Foundation

/// An iteration. Its models nest here, and `Iteration.ID` identifies one.
public enum Iteration {
    /// The identifier of an iteration. The API's iteration ids are 64-bit integers.
    public typealias ID = Identifier<Iteration, Int>

    /// The API's `IterationSlim`.
    ///
    /// Other resources embed it, such as a story's iterations.
    ///
    /// The V4 spec requires every one of these on `IterationSlim`, so they are read strictly. A slim iteration that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The iteration's identifier.
        public let id: Iteration.ID

        /// The iteration's name.
        public let name: String

        /// The address of the iteration's page on the web.
        public let appURL: URL

        /// The address of the iteration in the API.
        public let uri: URL

        public init(id: Iteration.ID, name: String, appURL: URL, uri: URL) {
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

            id = try container.decode(Iteration.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
