/// A field that lenient decoding left out, and why.
package struct DroppedField: Sendable, Equatable {
    /// The type the field was expected to be, such as `Int`.
    package let type: String

    /// Where the field is, such as `owner.age` or `entities[2].name`. Never the field's value.
    package let keyPath: String

    /// Why the field was left out.
    package let reason: Observer.DropReason

    package init(type: String, keyPath: String, reason: Observer.DropReason = .invalidType) {
        self.type = type
        self.keyPath = keyPath
        self.reason = reason
    }
}

/// Where a dropped field is reported.
///
/// Lenient decoding keeps one unexpected value from failing a whole page, so production loses a field and never
/// crashes. That must not be silent. The client hands each drop to its observer. A value of an unexpected type also
/// trips an assertion, which stops a Debug build so a broken API change is noticed in development, and does nothing
/// in a Release build. A field that is missing or null is only reported to the observer.
package enum DropReport {
    /// Told of each drop. The client sets this around a decode to reach its observer.
    @TaskLocal package static var sink: (@Sendable (DroppedField) -> Void)?

    /// What runs for each drop to stop a Debug build. It is `assertionFailure`, which does nothing in Release. A test
    /// that feeds a wrong type on purpose replaces it, so it records the drop and does not crash.
    @TaskLocal package static var trap: @Sendable (String) -> Void = { message in
        assertionFailure(message)
    }

    package static func report(_ drop: DroppedField) {
        sink?(drop)

        if drop.reason == .invalidType {
            trap("A field was dropped because it had an unexpected type: expected \(drop.type) at \(drop.keyPath)")
        }
    }
}
