import Foundation
import ShortcutKit

/// Gets a boolean key result and reads every field of it.
///
/// `type` says what the key result measures, and `measure` holds its three values in that kind's own type, so one
/// `switch` reads them. A response whose values do not match `type` throws a `DecodingError` that names the field.
///
/// Prints:
///
/// ```
/// Launch announced [boolean]
///   id         00000000-0000-4000-8000-0000000F0002
///   progress   0%
///   objective  Grow the business, id 14
///              https://app.shortcut.com/acme/milestone/14
///              https://api.app.shortcut.com/api/v4/acme/objectives/14
///   created    2026-12-03T17:01:03Z
///   updated    2026-12-03T18:09:37Z
///   uri        https://api.app.shortcut.com/api/v4/acme/key-results/00000000-0000-4000-8000-0000000f0002
///   initial    not done, recorded by Ada Example at 2026-12-03T17:01:03Z
///   current    not done, recorded by Ada Example at 2026-12-03T18:09:37Z
///   target     done, recorded by Ada Example at 2026-12-03T17:08:52Z
/// ```
func showBooleanKeyResult(_ id: KeyResult.ID, with client: ShortcutClient) async throws {
    let keyResult = try await client.keyResults(id).get()

    print("\(keyResult.name) [\(keyResult.type.rawValue)]")
    print("  id         \(keyResult.id.rawValue)")
    print("  progress   \(keyResult.progress)%")
    print("  objective  \(keyResult.objective.name), id \(keyResult.objective.id.rawValue)")
    print("             \(keyResult.objective.appURL)")
    print("             \(keyResult.objective.uri)")
    print("  created    \(keyResult.createdAt.formatted(.iso8601))")
    print("  updated    \(keyResult.updatedAt.formatted(.iso8601))")
    print("  uri        \(keyResult.uri)")

    // The three values, inside `measure`.
    guard case .boolean(let measurement) = keyResult.measure else {
        return
    }

    print("  initial    \(describe(measurement.initial))")
    print("  current    \(describe(measurement.current))")
    print("  target     \(describe(measurement.target))")
}

/// Each value is a `Reading`: the value, who recorded it and when.
private func describe(_ reading: Reading<Bool>) -> String {
    "\(text(reading.value)), recorded by \(reading.creator.name) at \(reading.createdAt.formatted(.iso8601))"
}

private func text(_ value: Bool) -> String {
    value ? "done" : "not done"
}
