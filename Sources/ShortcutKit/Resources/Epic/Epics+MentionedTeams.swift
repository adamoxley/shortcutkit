import Foundation

extension Epics.ByID {
    /// The teams mentioned in the epic. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/epics/\(self.id.rawValue)/mentioned-teams")
    }
}
