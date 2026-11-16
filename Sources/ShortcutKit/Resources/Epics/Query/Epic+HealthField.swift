extension Epic.Health {
    /// The fields of a health update that a call can ask for. The raw value is the API's name, and the same keys are
    /// decoded into ``Update``.
    public enum Field: String, QueryField, CodingKey {
        case id, status, text, author, objective
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

extension Fields where Field == Epic.Health.Field {
    /// The default: the status and its text, besides the `id` that is always asked for.
    public static var basic: Fields {
        [.status, .text]
    }
}
