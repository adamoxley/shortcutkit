extension Epic.Workflow {
    /// The fields of the epic workflow that a call can ask for. The raw value is the API's name, and the same keys are
    /// decoded into ``Entity``.
    public enum Field: String, QueryField, CodingKey {
        case id
        case defaultState = "default_epic_state"
        case states = "epic_states"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

extension Fields where Field == Epic.Workflow.Field {
    /// The default: the default state and the states, besides the `id` that is always asked for.
    public static var basic: Fields {
        [.defaultState, .states]
    }
}
