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
    public struct Slim: Decodable, Sendable, Hashable {
        /// The story link's identifier.
        public let id: StoryLink.ID

        /// The story the link starts from.
        public let subject: Story.Slim

        /// How the subject relates to the object, such as `blocks`.
        public let verb: String

        /// The story the link points to.
        public let object: Story.Slim

        /// The address of the story link in the API.
        public let uri: URL

        public init(id: StoryLink.ID, subject: Story.Slim, verb: String, object: Story.Slim, uri: URL) {
            self.id = id
            self.subject = subject
            self.verb = verb
            self.object = object
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, subject, verb, object, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(StoryLink.ID.self, forKey: .id)
            subject = try container.decode(Story.Slim.self, forKey: .subject)
            verb = try container.decode(String.self, forKey: .verb)
            object = try container.decode(Story.Slim.self, forKey: .object)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
