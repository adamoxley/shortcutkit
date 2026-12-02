import Foundation

extension Stories.ByID.ChecklistItems.ByID {
    /// The teams mentioned in the checklist item. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(
            client: client, path: "/stories/\(story.rawValue)/checklist-items/\(self.id.rawValue)/mentioned-teams")
    }
}
