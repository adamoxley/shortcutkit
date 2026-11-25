import Foundation

extension EntityTemplate {
    /// The API's `StoryTemplateSlim`: an identifier, a name, and the template's address in the API.
    ///
    /// A story carries it for the template it was made from. It is the same entity as an ``EntityTemplate/Full``: the
    /// id and name a story reports are the template's own, so the id can be passed to ``EntityTemplates/callAsFunction(_:)``.
    ///
    /// The V4 spec requires every one of these on `StoryTemplateSlim`, so they are read strictly. A slim template that
    /// leaves one out fails to decode, and so does the story that holds it. The address is under `story-templates`,
    /// which is not a route of the V4 API.
    @Entity(EntityTemplate.Field.self)
    public struct Slim: Hashable {
        /// The template's identifier.
        public let id: EntityTemplate.ID

        /// The template's name.
        public let name: String

        /// The address of the template in the API.
        public let uri: URL

        public init(id: EntityTemplate.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
