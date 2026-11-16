import Foundation
import ShortcutKit

/// Records the fields lenient decoding drops, and stands in for the Debug trap so a test that feeds a wrong type on
/// purpose reports it and does not crash.
final class DropCapture: @unchecked Sendable {
    private let lock = NSLock()
    private var recordedDrops: [DroppedField] = []
    private var recordedTraps: [String] = []

    var drops: [DroppedField] {
        lock.withLock { recordedDrops }
    }

    /// The messages the trap was given, which is what `assertionFailure` would have been given in a Debug build.
    var traps: [String] {
        lock.withLock { recordedTraps }
    }

    func run<Result>(_ body: () throws -> Result) rethrows -> Result {
        try DropReport.$sink.withValue(sink) {
            try DropReport.$trap.withValue(trap, operation: body)
        }
    }

    func runAsync<Result>(_ body: () async throws -> Result) async rethrows -> Result {
        try await DropReport.$sink.withValue(sink) {
            try await DropReport.$trap.withValue(trap) {
                try await body()
            }
        }
    }

    private var sink: @Sendable (DroppedField) -> Void {
        { [self] drop in lock.withLock { recordedDrops.append(drop) } }
    }

    private var trap: @Sendable (String) -> Void {
        { [self] message in lock.withLock { recordedTraps.append(message) } }
    }
}
