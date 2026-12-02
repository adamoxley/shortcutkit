import Foundation

extension Epics.ByID {
    /// The members mentioned in the epic. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(client: client, path: "/epics/\(self.id.rawValue)/mentioned-members")
    }
}
