import Foundation

extension LinkedFiles.ByID {
    /// The teams mentioned in the linked file. See ``Team/Listing``.
    public var mentionedTeams: Team.Listing {
        Team.Listing(client: client, path: "/linked-files/\(self.id.rawValue)/mentioned-teams")
    }
}
