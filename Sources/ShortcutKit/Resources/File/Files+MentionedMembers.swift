import Foundation

extension Files.ByID {
    /// The members mentioned in the file. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(client: client, path: "/files/\(self.id.rawValue)/mentioned-members")
    }
}
