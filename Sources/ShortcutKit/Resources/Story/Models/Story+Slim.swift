import Foundation

extension Story {
    /// The API's `StorySlim`: an identifier, a name, and the story's addresses on the web and in the API.
    ///
    /// Other resources embed it, such as the stories in an epic.
    ///
    /// The V4 spec requires every one of these on `StorySlim`, so they are read strictly. A slim story that leaves one
    /// out fails to decode, and so does the item that holds it.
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
