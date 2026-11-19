import Foundation

extension KeyResult {
    /// A key result's starting, current and target value, all of one type.
    public struct Measurement<Value: Hashable & Sendable>: Hashable, Sendable {
        /// The value the key result started at.
        public let initial: Reading<Value>

        /// The value it has now.
        public let current: Reading<Value>

        /// The value it is aiming for.
        public let target: Reading<Value>

        public init(initial: Reading<Value>, current: Reading<Value>, target: Reading<Value>) {
            self.initial = initial
            self.current = current
            self.target = target
        }
    }

    /// What a key result measures, with its three values in that kind's own type.
    ///
    /// The API sends a value as `boolean_value` or `numeric_value` and leaves it to the key result's `type` to say
    /// which. Here the kind is the case, so one `switch` reads all three values and none of them needs checking again.
    /// A percent and a numeric key result both hold decimals; the case tells them apart.
    ///
    /// ```swift
    /// switch keyResult.measure {
    /// case .percent(let measurement): print("\(measurement.current.value)% of \(measurement.target.value)%")
    /// case .numeric(let measurement): print("\(measurement.current.value) of \(measurement.target.value)")
    /// case .boolean(let measurement): print(measurement.current.value ? "done" : "not done")
    /// }
    /// ```
    public enum Measure: Hashable, Sendable {
        case boolean(Measurement<Bool>)
        case numeric(Measurement<Decimal>)
        case percent(Measurement<Decimal>)

        /// Reads each value as the type says it holds. It throws, naming the field, when a value is missing the one
        /// that `type` needs, or when a number is not a decimal.
        init(type: Kind, initial: KeyResultValue, current: KeyResultValue, target: KeyResultValue) throws {
            switch type {
            case .boolean:
                self = .boolean(try Self.measurement(initial, current, target, reading: Self.boolean))
            case .numeric:
                self = .numeric(try Self.measurement(initial, current, target, reading: Self.numeric))
            case .percent:
                self = .percent(try Self.measurement(initial, current, target, reading: Self.numeric))
            }
        }

        private static func measurement<Value>(
            _ initial: KeyResultValue,
            _ current: KeyResultValue,
            _ target: KeyResultValue,
            reading: (KeyResultValue, String) throws -> Reading<Value>
        ) throws -> Measurement<Value> {
            Measurement(
                initial: try reading(initial, Field.initialObservedValue.name),
                current: try reading(current, Field.currentObservedValue.name),
                target: try reading(target, Field.currentTargetValue.name)
            )
        }

        private static func boolean(_ value: KeyResultValue, in field: String) throws -> Reading<Bool> {
            guard let boolean = value.booleanValue else {
                throw missing("boolean_value", in: field)
            }

            return Reading(value: boolean, createdAt: value.createdAt, creator: value.creator)
        }

        private static func numeric(_ value: KeyResultValue, in field: String) throws -> Reading<Decimal> {
            guard let text = value.numericValue else {
                throw missing("numeric_value", in: field)
            }

            guard let number = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) else {
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: [ValueKey(field), ValueKey("numeric_value")],
                        debugDescription: "numeric_value is not a decimal number"
                    )
                )
            }

            return Reading(value: number, createdAt: value.createdAt, creator: value.creator)
        }

        private static func missing(_ key: String, in field: String) -> DecodingError {
            .keyNotFound(
                ValueKey(key),
                .init(
                    codingPath: [ValueKey(field)],
                    debugDescription: "The key result's type needs \(key), and the API did not send it"
                )
            )
        }

        private struct ValueKey: CodingKey {
            let stringValue: String
            let intValue: Int? = nil

            init(_ stringValue: String) {
                self.stringValue = stringValue
            }

            init(stringValue: String) {
                self.stringValue = stringValue
            }

            init?(intValue: Int) {
                nil
            }
        }
    }
}
