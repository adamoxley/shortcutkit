import Foundation

extension Epic {
    /// The API's `EpicSlim`: an identifier, a name, and the epic's addresses on the web and in the API.
    ///
    /// An epic operation returns it when no shape is given, or for ``Shape/slim``.
    ///
    /// The V4 spec requires every one of these on `EpicSlim`, so they are read strictly. A slim epic that leaves one
    /// out fails to decode, and so does the page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Epic.Field> {
            [.name, .appURL, .uri]
        }

        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String

        /// The address of the epic's page on the web.
        public let appURL: URL

        /// The address of the epic in the API.
        public let uri: URL

        public init(id: Epic.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            appURL = try container.decode(URL.self, forKey: .appURL)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
