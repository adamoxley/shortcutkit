import Foundation

extension Stories.ByID.ChecklistItems.ByID {
    /// The members mentioned in the checklist item. See ``Member/Listing``.
    public var mentionedMembers: Member.Listing {
        Member.Listing(
            client: client,
            path: "/stories/\(story.rawValue)/checklist-items/\(self.id.rawValue)/mentioned-members")
    }
}
