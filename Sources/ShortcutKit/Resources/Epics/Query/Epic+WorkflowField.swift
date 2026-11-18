extension Epic.Workflow {
    /// The fields of the epic workflow that a call can ask for.
    ///
    /// The raw value is the API's name for the field. The same keys are decoded into ``Full`` and ``Selection``, so what
    /// is requested and what is read cannot drift apart. The fields are sent in the order declared here.
    public enum Field: String, QueryField, CodingKey {
        case id
        case defaultState = "default_epic_state"
        case states = "epic_states"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
