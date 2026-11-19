import Foundation

/// A workflow state. Its models nest here, and `WorkflowState.ID` identifies one.
public enum WorkflowState {
    /// The identifier of a workflow state. The API's workflow state ids are 64-bit integers.
    public typealias ID = Identifier<WorkflowState, Int>

    /// The API's `WorkflowStateSlim`.
    ///
    /// Other resources embed it, such as a story's workflow state.
    ///
    /// The V4 spec requires every one of these on `WorkflowStateSlim`, so they are read strictly. A slim workflow state that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The workflow state's identifier.
        public let id: WorkflowState.ID

        /// The workflow state's name.
        public let name: String

        /// The name of the workflow the state belongs to.
        public let workflowName: String

        /// The address of the workflow state in the API.
        public let uri: URL

        public init(id: WorkflowState.ID, name: String, workflowName: String, uri: URL) {
            self.id = id
            self.name = name
            self.workflowName = workflowName
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
            case workflowName = "workflow_name"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(WorkflowState.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            workflowName = try container.decode(String.self, forKey: .workflowName)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
