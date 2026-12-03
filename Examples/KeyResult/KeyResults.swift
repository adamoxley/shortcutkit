import Foundation
import ShortcutKit

/// Walks every key result in the workspace with `for try await`, which fetches a page at a time as you read. Each one is
/// a `KeyResult.Full`. The key results of one objective are on `client.objectives(id).keyResults`.
func printEveryKeyResult(with client: ShortcutClient) async throws {
    for try await keyResult in client.keyResults.all(order: .descending(.updatedAt)) {
        print("\(keyResult.name)  \(keyResult.progress)%  (\(keyResult.objective.name))")
    }
}

/// Records a new value for a key result, and renames it. Only what you set is sent. A numeric or percent key result
/// takes `.numeric` with at most two decimal places, and a boolean one takes `.boolean`. A value of the wrong kind throws
/// `.validation`.
func record(
    _ value: Decimal, on id: KeyResult.ID, named name: String, with client: ShortcutClient
) async throws -> KeyResult.Full {
    try await client.keyResults(id).update(with: .init(name: .set(name), observedValue: .set(.numeric(value))))
}
