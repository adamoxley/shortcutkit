import Foundation

extension File {
    /// A file with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `external_id` and `thumbnail_url` nullable, so they are the only optional properties. A
    /// response that leaves any other field out fails to decode. The embedded lists hold the first few items only: read
    /// a list's total for the count, or list the stories with ``Files/ByID/stories``.
    ///
    /// The request names every field in ``File/Field``.
    @Entity(File.Field.self)
    public struct Full: Equatable {
        /// The file's identifier.
        public let id: File.ID

        /// The file's name.
        public let name: String

        /// The file's description.
        public let description: String

        /// The file's content type, such as `image/png`.
        public let contentType: String

        /// The file's size in bytes.
        public let size: Int

        /// The id the file has in another system, or `nil` when it has none.
        public let externalID: String?

        /// The address of the file's thumbnail, or `nil` when it has none.
        public let thumbnailURL: URL?

        /// The member who uploaded the file.
        public let uploader: Member.Slim

        /// When the file was uploaded.
        public let createdAt: Date

        /// When the file was last changed.
        public let updatedAt: Date

        /// The address of the file in the API.
        public let uri: URL

        /// The address the file can be downloaded from.
        public let url: URL

        /// The members mentioned in the file.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams mentioned in the file.
        public let mentionedTeams: EmbeddedList<Team.Slim>

        /// The stories that use the file.
        public let stories: EmbeddedList<Story.Slim>
    }
}
