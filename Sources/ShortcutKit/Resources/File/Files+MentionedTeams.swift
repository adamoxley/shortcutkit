import Foundation

extension Files.ByID {
    /// The teams mentioned in the file. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/files/\(self.id.rawValue)/mentioned-teams")
    }
}
