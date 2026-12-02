import Foundation

extension Stories.ByID.Comments.ByID {
    /// The teams mentioned in the comment. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/stories/\(story.rawValue)/comments/\(self.id.rawValue)/mentioned-teams")
    }
}
