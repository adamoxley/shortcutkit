import Foundation
import ShortcutKit

/// Reads every field of a boolean key result from `booleanKeyResultJSON`, which is in `KeyResultJSON.swift`.
///
/// `type` says what the key result measures, and `measure` holds its three values in that kind's own type, so one
/// `switch` reads them. A response whose values do not match `type` fails to decode.
///
/// Prints:
///
/// ```
/// Launch is live [boolean]
///   id         00000000-0000-4000-8000-000000000009
///   progress   0%
///   objective  Ship v2, id 1
///              https://app.shortcut.com/acme/objective/1
///              https://api.app.shortcut.com/api/v4/acme/objectives/1
///   created    2026-01-01T09:00:00Z
///   updated    2026-03-01T09:00:00Z
///   uri        https://api.app.shortcut.com/api/v4/acme/key-results/00000000-0000-4000-8000-000000000009
///   initial    not done, recorded by Grace Example at 2026-01-01T09:00:00Z
///   current    not done, recorded by Grace Example at 2026-03-01T09:00:00Z
///   target     done, recorded by Grace Example at 2026-01-01T09:00:00Z
/// ```
func showBooleanKeyResult() throws {
    let keyResult = try keyResultDecoder().decode(KeyResult.Full.self, from: Data(booleanKeyResultJSON.utf8))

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
