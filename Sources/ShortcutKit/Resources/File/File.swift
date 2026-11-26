import Foundation

/// A file uploaded to Shortcut and attached to stories.
public enum File {
    /// The identifier of a file. The API's file ids are 64-bit integers.
    public typealias ID = Identifier<File, Int>

    /// A short form of a file, which other resources embed, such as a story's files.
    ///
    /// Every property is required, so a slim file that leaves one out fails to decode, and so does the item that holds
    /// it.
    @Entity(File.Field.self)
    public struct Slim: Hashable {
        /// The file's identifier.
        public let id: File.ID

        /// The file's name.
        public let name: String

        /// The address of the file in the API.
        public let uri: URL

        public init(id: File.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
