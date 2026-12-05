import Foundation

/// Who the current token belongs to: the member, the workspace it is connected to, and what it is allowed to do.
///
/// The endpoint takes no parameters, so there is no field selection and the result is always the same shape. The member
/// is a ``Member/Full``, because the endpoint returns the API's `Member`. Every property of `Whoami` is optional,
/// because the V4 schema declares no required fields.
public struct Whoami: Equatable, Sendable, Decodable {
    /// The workspace a token is connected to.
    public struct Workspace: Equatable, Sendable, Decodable {
        /// The identifier of a workspace. The API's workspace ids are UUIDs.
        public typealias ID = Identifier<Workspace, UUID>

        /// The workspace's identifier.
        public let id: ID?

        /// The workspace's name.
        public let name: String?

        /// The workspace's slug, such as `acme`. It is not compared with the slug of the identity the client was built
        /// with: that check belongs to the caller.
        public let slug: String?

        /// The address of the workspace on the web.
        public let appURL: URL?

        private enum CodingKeys: String, CodingKey {
            case id, name, slug
            case appURL = "app_url"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = container.lenient(.id)
            name = container.lenient(.name)
            slug = container.lenient(.slug)
            appURL = container.lenient(.appURL)
        }
    }

    /// The member the token belongs to.
    public let member: Member.Full?

    /// The workspace the token is connected to.
    public let workspace: Workspace?

    /// What the token is allowed to do, as the API names each scope.
    public let scopes: [String]?

    /// The workspace's default workflow. A team that sets its own has it as ``Team/Full/defaultWorkflow``.
    public let defaultWorkflow: Workflow.Slim?

    /// The state a new story starts in, in the workspace's default workflow.
    public let defaultWorkflowState: WorkflowState.Slim?

    private enum CodingKeys: String, CodingKey {
        case member, workspace, authorization
        case defaultWorkflow = "default_workflow"
        case defaultWorkflowState = "default_workflow_state"
    }

    private struct Authorization: Decodable {
        let scopes: [String]?

        private enum CodingKeys: String, CodingKey {
            case scopes
        }

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            scopes = container.lenient(.scopes)
        }
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        member = container.lenient(.member)
        workspace = container.lenient(.workspace)
        scopes = container.lenient(.authorization, as: Authorization.self)?.scopes
        defaultWorkflow = container.lenient(.defaultWorkflow)
        defaultWorkflowState = container.lenient(.defaultWorkflowState)
    }
}
