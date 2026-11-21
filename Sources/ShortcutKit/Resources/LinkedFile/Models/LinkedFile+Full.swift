import Foundation

extension LinkedFile {
    /// A linked file with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `content_type`, `description`, `size` and `thumbnail_url` nullable, so they are the only
    /// optional properties. A response that leaves any other field out fails to decode. The embedded lists hold the
    /// first few items only: read a list's total for the count, or list the stories with
    /// ``LinkedFiles/ByID/stories``.
    ///
    /// The request names every field in ``LinkedFile/Field``.
    @Entity(LinkedFile.Field.self)
    public struct Full: Equatable {
        /// The linked file's identifier.
        public let id: LinkedFile.ID

        /// The linked file's name.
        public let name: String

        /// The linked file's description, or `nil` when it has none.
        public let description: String?

        /// The integration type, such as `google`, `dropbox`, `box`, `onedrive` or `url`.
        public let type: String

        /// The content type of the file, or `nil` when it is not known.
        public let contentType: String?

        /// The size of the file, or `nil` when it is not available.
        public let size: Int?

        /// The address of the file's thumbnail, or `nil` when the integration gave none.
        public let thumbnailURL: URL?

        /// The member who linked the file.
        public let uploader: Member.Slim

        /// When the file was linked.
        public let createdAt: Date

        /// When the linked file was last changed.
        public let updatedAt: Date

        /// The address of the linked file in the API.
        public let uri: URL

        /// The address the file is at.
        public let url: URL

        /// The members mentioned in the linked file.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams mentioned in the linked file.
        public let mentionedTeams: EmbeddedList<Team.Slim>

        /// The stories that use the linked file.
        public let stories: EmbeddedList<Story.Slim>
    }
}
