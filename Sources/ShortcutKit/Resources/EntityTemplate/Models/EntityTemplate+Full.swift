import Foundation

extension EntityTemplate {
    /// An entity template with every field the API describes.
    ///
    /// The V4 spec marks no field of an entity template required, but the API always sends every field here but the
    /// author, so only that one is optional. A response that leaves any other field out fails to decode.
    ///
    /// The request names every field in ``EntityTemplate/Field``.
    @Entity(EntityTemplate.Field.self)
    public struct Full: Equatable {
        /// The template's identifier.
        public let id: EntityTemplate.ID

        /// The template's name.
        public let name: String

        /// The member who created the template, or `nil` when the API leaves it out.
        public let author: Member.Slim?

        /// The story fields the template stores. The API does not apply them to a story.
        public let storyContents: EntityTemplate.StoryContents

        /// When the template was made.
        public let createdAt: Date

        /// When the template was last changed.
        public let updatedAt: Date

        /// When someone last made something from the template. A template that has never been used reports when it
        /// was made.
        public let lastUsedAt: Date

        /// The address of the template in the API.
        public let uri: URL
    }
}
