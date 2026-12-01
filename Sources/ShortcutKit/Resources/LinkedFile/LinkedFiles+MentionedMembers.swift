import Foundation

extension LinkedFiles.ByID {
    /// The members mentioned in the linked file. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(client: client, path: "/linked-files/\(self.id.rawValue)/mentioned-members")
    }
}
