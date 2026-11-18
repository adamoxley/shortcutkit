extension Epic.State {
    /// The fields of an epic workflow state that a call can ask for.
    ///
    /// The raw value is the API's name for the field. The same keys are decoded into ``Slim``, ``Full`` and
    /// ``Selection``, so what is requested and what is read cannot drift apart. The fields are sent in the order
    /// declared here.
    public enum Field: String, QueryField, CodingKey {
        case id, name, description, color, position
        case kind = "type"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
