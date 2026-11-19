import Foundation

/// A story link. Its models nest here, and `StoryLink.ID` identifies one.
public enum StoryLink {
    /// The identifier of a story link. The API's story link ids are 64-bit integers.
    public typealias ID = Identifier<StoryLink, Int>

    /// The API's `StoryLinkSlim`.
    ///
    /// Other resources embed it, such as a story's links.
    ///
    /// The V4 spec requires every one of these on `StoryLinkSlim`, so they are read strictly. A slim story link that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(StoryLink.Field.self)
    public struct Slim: Hashable {
        /// The story link's identifier.
        public let id: StoryLink.ID

        /// The story the link starts from.
        public let subject: Story.Slim

        /// How the subject relates to the object.
        public let verb: StoryLink.Verb

        /// The story the link points to.
        public let object: Story.Slim

        /// The address of the story link in the API.
        public let uri: URL

        public init(id: StoryLink.ID, subject: Story.Slim, verb: StoryLink.Verb, object: Story.Slim, uri: URL) {
            self.id = id
            self.subject = subject
            self.verb = verb
            self.object = object
            self.uri = uri
        }
    }
}
