import Foundation

/// A workflow. Its models nest here, and `Workflow.ID` identifies one.
public enum Workflow {
    /// The identifier of a workflow. The API's workflow ids are 64-bit integers.
    public typealias ID = Identifier<Workflow, Int>

    /// The API's `WorkflowSlim`.
    ///
    /// Other resources embed it, such as a story's workflow.
    ///
    /// The V4 spec requires every one of these on `WorkflowSlim`, so they are read strictly. A slim workflow that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(Workflow.Field.self)
    public struct Slim: Hashable {
        /// The workflow's identifier.
        public let id: Workflow.ID

        /// The workflow's name.
        public let name: String

        /// The address of the workflow in the API.
        public let uri: URL

        public init(id: Workflow.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
