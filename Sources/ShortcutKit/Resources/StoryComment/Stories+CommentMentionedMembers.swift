import Foundation

extension Stories.ByID.Comments.ByID {
    /// The members mentioned in the comment. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(
            client: client, path: "/stories/\(story.rawValue)/comments/\(self.id.rawValue)/mentioned-members")
    }
}
