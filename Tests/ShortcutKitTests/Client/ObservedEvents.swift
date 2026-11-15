import Foundation
import ShortcutKit

/// Collects what an observer is told, so a test can read it back.
final class ObservedEvents: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [Observer.Event] = []

    var observer: Observer {
        Observer { [self] event in
            lock.withLock { events.append(event) }
        }
    }

    var all: [Observer.Event] {
        lock.withLock { events }
    }
}
