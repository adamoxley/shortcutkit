import Foundation

extension Epic {
    /// The workspace's epic workflow. It belongs to the workspace, not to any one epic.
    public enum Workflow {
        /// The identifier of the epic workflow. The API's workflow ids are 64-bit integers.
        public typealias ID = Identifier<Workflow, Int>
    }
}
