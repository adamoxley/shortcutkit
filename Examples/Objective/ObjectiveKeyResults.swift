import Foundation
import ShortcutKit

// An objective's key results are listed on `client.objectives(id).keyResults`. Each is a `KeyResult.Full`, with its
// progress and a `measure` that says what it measures: a percent, a number or a yes or no.

/// Prints each key result and how far along it is.
func printKeyResults(of objective: Objective.ID, with client: ShortcutClient) async throws {
    for try await keyResult in client.objectives(objective).keyResults.all() {
        print("\(keyResult.name): \(keyResult.progress)%")
    }
}

/// The average progress of an objective's key results, or `nil` when it has none. Progress is a whole percent that the
/// API works out.
func averageProgress(of objective: Objective.ID, with client: ShortcutClient) async throws -> Double? {
    var progress: [Int] = []

    for try await keyResult in client.objectives(objective).keyResults.all() {
        progress.append(keyResult.progress)
    }

    guard !progress.isEmpty else {
        return nil
    }

    return Double(progress.reduce(0, +)) / Double(progress.count)
}
