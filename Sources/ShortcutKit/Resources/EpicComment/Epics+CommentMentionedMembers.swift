import Foundation

extension Epics.ByID.Comments.ByID {
    /// The members mentioned in the comment. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(
            client: client, path: "/epics/\(epic.rawValue)/comments/\(self.id.rawValue)/mentioned-members")
    }
}
