import Foundation
import ShortcutKit

/// Creates up to 100 iterations in one call. The page that comes back holds every new iteration, newest first, which is
/// not the order you sent them in. A name outside the limits throws `.validation` before anything is sent, naming the
/// iteration by its place in the list, such as `iterations[1].name`.
func createSeveralIterations(with client: ShortcutClient) async throws -> [Iteration.ID] {
    let page = try await client.iterations.create([
        .init(
            name: "Sprint 12", startDate: CalendarDay(year: 2027, month: 3, day: 1),
            endDate: CalendarDay(year: 2027, month: 3, day: 14)),
        .init(
            name: "Sprint 13", startDate: CalendarDay(year: 2027, month: 3, day: 15),
            endDate: CalendarDay(year: 2027, month: 3, day: 28)),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 iterations in one call, each with its id and the fields to change. Only the fields you set are
/// sent.
func renameIterations(_ ids: (Iteration.ID, Iteration.ID), with client: ShortcutClient) async throws {
    _ = try await client.iterations.update([
        .init(id: ids.0, fields: .init(name: .set("Sprint 12 (extended)"))),
        .init(id: ids.1, fields: .init(endDate: .set(CalendarDay(year: 2027, month: 4, day: 4)))),
    ])
}

/// Deletes up to 100 iterations in one call. An id that is not an iteration throws `.validation`, and none of them is
/// deleted.
func deleteSeveralIterations(_ ids: [Iteration.ID], with client: ShortcutClient) async throws {
    try await client.iterations.delete(ids)
}
