import Foundation

/// A workflow: the ordered states a story moves through.
public enum Workflow {
    /// The identifier of a workflow. The API's workflow ids are 64-bit integers.
    public typealias ID = Identifier<Workflow, Int>

    /// A short form of a workflow, which other resources embed, such as a story's workflow.
    ///
    /// Every property is required, so a slim workflow that leaves one out fails to decode, and so does the item that
    /// holds it.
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
