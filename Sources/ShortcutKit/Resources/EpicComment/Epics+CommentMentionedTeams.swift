import Foundation

extension Epics.ByID.Comments.ByID {
    /// The teams mentioned in the comment. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/epics/\(epic.rawValue)/comments/\(self.id.rawValue)/mentioned-teams")
    }
}
