extension KeyResult {
    /// What a list of key results can be ordered by. The raw value is what the API uses for `order_by`.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
