import Foundation

extension Workflow {
    /// The fields a list of workflows can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
    }
}
