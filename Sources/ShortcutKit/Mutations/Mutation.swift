/// What to do with a field when updating a resource: leave it alone, or set it.
///
/// There is deliberately no way to clear a `Mutation`. A field the API cannot clear uses `Mutation`, so trying to clear
/// it does not compile. A field the API can clear uses ``NullableMutation``.
public enum Mutation<Value: Sendable>: Sendable {
    /// The field is not sent, so the API leaves it as it is.
    case unchanged

    /// The field is sent with this value.
    case set(Value)
}

extension Mutation: Equatable where Value: Equatable {}
