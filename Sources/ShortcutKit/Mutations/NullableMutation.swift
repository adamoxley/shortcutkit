/// What to do with a field the API can clear when updating a resource: leave it alone, set it, or clear it.
public enum NullableMutation<Value: Sendable>: Sendable {
    /// The field is not sent, so the API leaves it as it is.
    case unchanged

    /// The field is sent with this value.
    case set(Value)

    /// The field is sent as `null`, which clears it.
    case clear
}

extension NullableMutation: Equatable where Value: Equatable {}
