import Foundation

extension Iterations.ByID {
    /// The iteration's counts and points by state.
    ///
    /// The route takes no `fields`, so the answer is always every property of ``Iteration/Stats``.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration.
    public func stats() async throws -> Iteration.Stats {
        try await client.perform(GetIterationStatsRequest(id: id)).entity
    }
}
