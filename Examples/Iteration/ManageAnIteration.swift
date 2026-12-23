import Foundation
import ShortcutKit

/// Gets one iteration. It is a `Iteration.Full`. A missing iteration throws `.notFound`.
func printAnIteration(_ id: Iteration.ID, with client: ShortcutClient) async throws {
    let iteration = try await client.iterations(id).get()

    print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")

    if let description = iteration.description {
        print(description)
    }
}

/// Creates an iteration from one typed value. A name, a start day and an end day are needed. A day has no time zone,
/// and is sent as `yyyy-MM-dd`.
func createAnIteration(with client: ShortcutClient, teams: [Team.ID]) async throws -> Iteration.Full {
    try await client.iterations.create(
        .init(
            name: "Sprint 12",
            startDate: CalendarDay(year: 2026, month: 11, day: 2),
            endDate: CalendarDay(year: 2026, month: 11, day: 15),
            description: "Onboarding work.",
            teamIDs: teams
        )
    )
}

/// Changes some fields and leaves the rest. Only what you set is sent. Followers and teams can be replaced, added to
/// and removed from.
func moveAnIterationBack(_ id: Iteration.ID, newEnd: CalendarDay, with client: ShortcutClient) async throws {
    _ = try await client.iterations(id).update(with: .init(endDate: .set(newEnd), name: .set("Sprint 12 (extended)")))
}

/// Deletes an iteration. A missing one throws `.notFound`.
func deleteAnIteration(_ id: Iteration.ID, with client: ShortcutClient) async throws {
    try await client.iterations(id).delete()
}

/// An iteration's counts and points by state, from the one stats request. The route takes no `fields`. A team's are
/// read the same way with `client.teams(id).stats()`.
func iterationProgress(of id: Iteration.ID, with client: ShortcutClient) async throws -> Double {
    let stats = try await client.iterations(id).stats()

    guard stats.numPoints > 0 else {
        return 0
    }

    return Double(stats.numPointsDone) / Double(stats.numPoints)
}
