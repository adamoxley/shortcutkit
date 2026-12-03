import Foundation
import ShortcutKit

/// Your own model can ask for `measure` by name. The request then names `type` and all three value fields, and the
/// property is checked against the type of `KeyResult.Field.measure`.
@Entity(KeyResult.Field.self)
struct KeyResultProgress {
    let id: KeyResult.ID
    let name: String
    let measure: KeyResult.Measure
}

func showYourOwnKeyResultModel(_ id: KeyResult.ID, with client: ShortcutClient) async throws {
    let progress = try await client.keyResults(id).get(KeyResultProgress.self)

    switch progress.measure {
    case .percent(let measurement):
        print("\(progress.name): \(measurement.current.value)% of \(measurement.target.value)%")
    case .numeric(let measurement):
        print("\(progress.name): \(measurement.current.value) of \(measurement.target.value)")
    case .boolean(let measurement):
        print("\(progress.name): \(measurement.current.value ? "done" : "not done")")
    }
}
