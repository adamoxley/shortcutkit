extension Epic.State {
    /// The fields of an epic workflow state that a call can ask for. The raw value is the API's name, and the same keys
    /// are decoded into ``Entity``.
    public enum Field: String, QueryField, CodingKey {
        case id, name, description, color, position
        case kind = "type"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

extension Fields where Field == Epic.State.Field {
    /// The default: the name and the kind, besides the `id` that is always asked for.
    public static var basic: Fields {
        [.name, .kind]
    }
}
