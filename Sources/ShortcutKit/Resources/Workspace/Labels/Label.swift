import Foundation

/// A label. Its models nest here, and `Label.ID` identifies one.
public enum Label {
    /// The identifier of a label. The API's label ids are 64-bit integers.
    public typealias ID = Identifier<Label, Int>

    /// The API's `LabelSlim`: an identifier, a name, and the label's addresses on the web and in the API.
    ///
    /// Other resources embed it, such as an epic's labels.
    ///
    /// The V4 spec requires every one of these on `LabelSlim`, so they are read strictly. A slim label that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The label's identifier.
        public let id: Label.ID

        /// The label's name.
        public let name: String

        /// The address of the label's page on the web.
        public let appURL: URL

        /// The address of the label in the API.
        public let uri: URL

        public init(id: Label.ID, name: String, appURL: URL, uri: URL) {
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

            id = try container.decode(Label.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
