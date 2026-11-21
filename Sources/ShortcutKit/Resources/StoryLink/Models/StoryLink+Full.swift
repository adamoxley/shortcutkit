import Foundation

extension StoryLink {
    /// A story link with every field the API describes. The V4 spec marks none of them nullable.
    ///
    /// The request names every field in ``StoryLink/Field``.
    @Entity(StoryLink.Field.self)
    public struct Full: Equatable {
        /// The link's identifier.
        public let id: StoryLink.ID

        /// The story that acts on the object.
        public let subject: Story.Slim

        /// How the subject acts on the object.
        public let verb: StoryLink.Verb

        /// The story the subject acts on.
        public let object: Story.Slim

        /// When the link was made.
        public let createdAt: Date

        /// When the link was last changed.
        public let updatedAt: Date

        /// The address of the link in the API.
        public let uri: URL
    }
}
