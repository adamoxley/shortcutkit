import Foundation

extension WorkflowState {
    /// The fields a list of workflow states can be ordered by.
    public enum OrderField: String, OrderableField {
        case position
    }
}
