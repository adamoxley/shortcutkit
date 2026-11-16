extension Epic.Health {
    /// The fields a list of an epic's health updates can be ordered by.
    public enum OrderField: String, OrderableField {
        /// When each update was last changed.
        case updatedAt = "updated_at"

        /// When each update was made.
        case createdAt = "created_at"
    }
}
