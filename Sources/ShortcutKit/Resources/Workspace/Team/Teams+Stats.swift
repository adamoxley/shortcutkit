import Foundation

extension Teams.ByID {
    /// The team's counts of stories by state, and of its started epics.
    ///
    /// The route takes no `fields`, so the answer is always every property of ``Team/Stats``.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such team.
    public func stats() async throws -> Team.Stats {
        try await client.perform(GetTeamStatsRequest(id: id)).entity
    }
}
