import Foundation
import ShortcutKit

/// Gets one iteration. Without a shape it is an `Iteration.Slim`. A missing iteration throws `.notFound`.
func printAnIteration(_ id: Iteration.ID, with client: ShortcutClient) async throws {
    let iteration = try await client.iterations(id).get(.full)

    print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")
    print(iteration.description ?? "No description")
}

/// Creates an iteration from one typed value. A name, a start day and an end day are needed. A day has no time zone,
/// and is sent as `yyyy-MM-dd`.
func createAnIteration(with client: ShortcutClient, teams: [Team.ID]) async throws -> Iteration.Slim {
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
