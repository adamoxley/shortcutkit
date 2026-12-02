import Foundation

extension Stories.ByID {
    /// The members mentioned in the story. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(client: client, path: "/stories/\(self.id.rawValue)/mentioned-members")
    }
}
