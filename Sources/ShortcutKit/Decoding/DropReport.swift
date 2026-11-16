/// A field that lenient decoding left out because its value had an unexpected type.
package struct DroppedField: Sendable, Equatable {
    /// The type the field was expected to be, such as `Int`.
    package let type: String

    /// Where the field is, such as `owner.age` or `entities[2].name`. Never the field's value.
    package let keyPath: String

    package init(type: String, keyPath: String) {
        self.type = type
        self.keyPath = keyPath
    }
}

/// Where a dropped field is reported.
///
/// Lenient decoding keeps one unexpected value from failing a whole page, so production loses a field and never
/// crashes. That must not be silent. A drop trips an assertion, which stops a Debug build so a broken API change is
/// noticed in development, and does nothing in a Release build. The client also hands each drop to its observer.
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
        trap("A field was dropped because it had an unexpected type: expected \(drop.type) at \(drop.keyPath)")
    }
}
