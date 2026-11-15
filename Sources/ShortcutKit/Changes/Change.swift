/// What to do with a field when updating a resource: leave it alone, or set it.
///
/// There is deliberately no way to clear a `Change`. A field the API cannot clear uses `Change`, so trying to clear
/// it does not compile. A field the API can clear uses ``NullableChange``.
public enum Change<Value: Sendable>: Sendable {
    /// The field is not sent, so the API leaves it as it is.
    case unchanged

    /// The field is sent with this value.
    case set(Value)
}

extension Change: Equatable where Value: Equatable {}
