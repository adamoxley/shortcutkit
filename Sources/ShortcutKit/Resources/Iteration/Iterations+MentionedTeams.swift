import Foundation

extension Iterations.ByID {
    /// The teams mentioned in the iteration. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/iterations/\(self.id.rawValue)/mentioned-teams")
    }
}
