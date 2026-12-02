import Foundation

extension Iterations.ByID {
    /// The members mentioned in the iteration. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(client: client, path: "/iterations/\(self.id.rawValue)/mentioned-members")
    }
}
