import Foundation
import ShortcutKit

/// Walks every key result in the workspace with `for try await`, which fetches a page at a time as you read. Each one
/// is a `KeyResult.Full`. The key results of one objective are on `client.objectives(id).keyResults`.
func printEveryKeyResult(with client: ShortcutClient) async throws {
    for try await keyResult in client.keyResults.all(order: .descending(.updatedAt)) {
        print("\(keyResult.name)  \(keyResult.progress)%  (\(keyResult.objective.name))")
    }
}

/// Gets one key result. `measure` holds its initial, current and target values in the type of its kind, so one `switch`
/// reads them: a percent and a numeric key result hold a `Decimal`, and a boolean one holds a `Bool`.
func showKeyResult(_ id: KeyResult.ID, with client: ShortcutClient) async throws {
    do {
        let keyResult = try await client.keyResults(id).get()

        switch keyResult.measure {
        case .percent(let measurement):
            print("\(keyResult.name): \(measurement.current.value)% of \(measurement.target.value)%")
        case .numeric(let measurement):
            print("\(keyResult.name): \(measurement.current.value) of \(measurement.target.value)")
        case .boolean(let measurement):
            print("\(keyResult.name): \(measurement.current.value ? "done" : "not done")")
        }
    } catch ShortcutError.notFound {
        print("There is no such key result.")
    }
}

/// Records a new value for a key result, and renames it. Only what you set is sent. A numeric or percent key result
/// takes `.numeric` with at most two decimal places, and a boolean one takes `.boolean`. A value of the wrong kind
/// throws `.validation`.
func record(
    _ value: Decimal, on id: KeyResult.ID, named name: String, with client: ShortcutClient
) async throws -> KeyResult.Full {
    try await client.keyResults(id).update(with: .init(name: .set(name), observedValue: .set(.numeric(value))))
}

/// A boolean key result takes `.boolean`. The target is set the same way, so a key result can be aimed at `false` as
/// well as `true`.
func markDone(_ id: KeyResult.ID, with client: ShortcutClient) async throws -> KeyResult.Full {
    try await client.keyResults(id).update(with: .init(observedValue: .set(.boolean(true))))
}
