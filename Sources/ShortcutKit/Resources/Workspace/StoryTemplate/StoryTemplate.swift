import Foundation

/// A story template. Its models nest here, and `StoryTemplate.ID` identifies one.
public enum StoryTemplate {
    /// The identifier of a story template. The API's story template ids are UUIDs.
    public typealias ID = Identifier<StoryTemplate, UUID>

    /// The API's `StoryTemplateSlim`.
    ///
    /// Other resources embed it, such as the template a story was made from.
    ///
    /// The V4 spec requires every one of these on `StoryTemplateSlim`, so they are read strictly. A slim story template that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(StoryTemplate.Field.self)
    public struct Slim: Hashable {
        /// The story template's identifier.
        public let id: StoryTemplate.ID

        /// The story template's name.
        public let name: String

        /// The address of the story template in the API.
        public let uri: URL

        public init(id: StoryTemplate.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
