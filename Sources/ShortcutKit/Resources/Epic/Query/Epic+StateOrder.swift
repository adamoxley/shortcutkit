extension Epic.State {
    /// The fields a list of epic states can be ordered by. The API orders by position in the workflow.
    public enum OrderField: String, OrderableField {
        case position
    }
}
