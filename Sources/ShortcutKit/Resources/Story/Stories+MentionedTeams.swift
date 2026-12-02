import Foundation

extension Stories.ByID {
    /// The teams mentioned in the story. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/stories/\(self.id.rawValue)/mentioned-teams")
    }
}
