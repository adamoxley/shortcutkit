import Foundation
import ShortcutKit

/// A model of your own. Mark it with `@Entity` and give it the properties you want, named after the iteration's
/// fields. Only those fields are requested, and each property's type is checked against the field's.
@Entity(Iteration.Field.self)
struct IterationDates {
    let id: Iteration.ID
    let name: String
    let startDate: String
    let endDate: String

    var summary: String { "\(name): \(startDate) to \(endDate)" }
}

func printTheDates(_ id: Iteration.ID, with client: ShortcutClient) async throws {
    let iteration = try await client.iterations(id).get(IterationDates.self)

    print(iteration.summary)
}
