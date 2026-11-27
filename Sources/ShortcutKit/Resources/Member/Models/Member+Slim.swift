import Foundation

extension Member {
    /// A short form of a member, which other resources embed, such as an epic's owners. A member operation returns it
    /// for ``Shape/slim``.
    ///
    /// Every property is required, so a slim member that leaves one out fails to decode, and so does the epic or page
    /// that holds it.
    @Entity(Member.Field.self)
    public struct Slim: Hashable {
        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String

        /// The address of the member in the API.
        public let uri: URL

        public init(id: Member.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
