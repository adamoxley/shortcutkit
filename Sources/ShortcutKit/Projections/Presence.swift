/// A field's three possible states in a response: not there, `null`, or a value.
///
/// Most properties collapse the first two to `nil`. Use `Presence` only where something needs to tell them apart,
/// such as an update that must know whether a field was cleared or never sent.
package enum Presence<Value: Sendable>: Sendable {
    case absent
    case null
    case value(Value)
}

extension Presence: Equatable where Value: Equatable {}
