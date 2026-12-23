import Foundation

extension AgentSession {
    /// A key that makes a write to an agent session safe to repeat.
    ///
    /// The API stores what a key made. Repeating a request with the same key and the same body returns what was stored
    /// and writes nothing again, and the same key with a different body is a ``ShortcutError/conflict(_:)``. So make the
    /// key once, before the first attempt, and send that same key on every retry.
    ///
    /// ```swift
    /// let key = AgentSession.IdempotencyKey()
    /// ```
    ///
    /// A key is unique within one session for one agent.
    public struct IdempotencyKey: Hashable, Sendable, Encodable, CustomStringConvertible {
        /// The characters of the key.
        public let value: String

        /// A new key that has not been used before.
        public init() {
            value = UUID().uuidString.lowercased()
        }

        /// A key of your own, for example one derived from the work it stands for.
        ///
        /// - Parameter value: 1 to 256 characters, which must not start with `shortcut:`. The API reserves that prefix
        ///   for the activities Shortcut adds itself.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `idempotency_key`, when the value is empty,
        ///   too long or starts with `shortcut:`.
        public init(_ value: String) throws {
            guard (1...256).contains(value.count) else {
                throw ShortcutError.validation(
                    fields: [.init(name: "idempotency_key", reason: "must be 1 to 256 characters")], response: nil)
            }

            guard !value.hasPrefix("shortcut:") else {
                throw ShortcutError.validation(
                    fields: [.init(name: "idempotency_key", reason: "must not start with shortcut:")], response: nil)
            }

            self.value = value
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(value)
        }

        public var description: String {
            value
        }
    }
}
