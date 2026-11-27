import Foundation

extension Story {
    /// A short form of a story, which other resources embed, such as the stories in an epic.
    ///
    /// Every property is required, so a slim story that leaves one out fails to decode, and so does the item that holds
    /// it.
    @Entity(Story.Field.self)
    public struct Slim: Hashable {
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
    }
}
