extension EntityTemplate {
    /// The fields a list of entity templates can be ordered by. The API orders by when a template was last changed
    /// only. With no order the newest change comes first.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
