import Foundation

extension Epics.ByID {
    /// The epic's counts and points by state, and its average cycle and lead time.
    ///
    /// The route takes no `fields`, so the answer is always every property of ``Epic/Stats``.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func stats() async throws -> Epic.Stats {
        try await client.perform(GetEpicStatsRequest(id: id)).entity
    }
}
