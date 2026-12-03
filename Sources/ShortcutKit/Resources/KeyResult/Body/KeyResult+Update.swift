import Foundation

extension KeyResult {
    /// A value to give a key result: a `true` or `false`, or a number. Which one the key result takes depends on its
    /// ``Kind``: a boolean key result takes a boolean, and a numeric or percent one takes a number.
    public enum NewValue: Hashable, Sendable, Encodable {
        case boolean(Bool)
        case numeric(Decimal)

        private enum CodingKeys: String, CodingKey {
            case booleanValue = "boolean_value"
            case numericValue = "numeric_value"
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            switch self {
            case .boolean(let value):
                try container.encode(value, forKey: .booleanValue)
            case .numeric(let value):
                try container.encode("\(value)", forKey: .numericValue)
            }
        }

        /// Whether the value is one the API accepts. A number has at most two decimal places.
        var isValid: Bool {
            guard case .numeric(let value) = self else {
                return true
            }

            var scaled = value * 100
            var rounded = Decimal()
            NSDecimalRound(&rounded, &scaled, 0, .plain)

            return rounded == scaled
        }
    }

    /// The mutations to make to a key result. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    ///
    /// ```swift
    /// let keyResult = try await client.keyResults(id).update(with: .init(observedValue: .set(.numeric(42))))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// The value the key result started at.
        public var initialObservedValue: Mutation<NewValue>

        /// The key result's name, up to 1,024 characters.
        public var name: Mutation<String>

        /// The value the key result has now.
        public var observedValue: Mutation<NewValue>

        /// The value the key result is aiming for.
        public var targetValue: Mutation<NewValue>

        /// The fields whose value is outside the API's limits, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, name.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "name", reason: "must be at most 1,024 characters"))
            }

            for (key, mutation) in [
                ("initial_observed_value", initialObservedValue), ("observed_value", observedValue),
                ("target_value", targetValue),
            ] {
                if case .set(let value) = mutation, !value.isValid {
                    fields.append(.init(name: key, reason: "must have at most two decimal places"))
                }
            }

            return fields
        }
    }
}
