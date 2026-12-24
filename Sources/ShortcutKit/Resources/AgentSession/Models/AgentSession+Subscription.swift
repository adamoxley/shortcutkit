import Foundation

extension AgentSession {
    /// Whether an agent's installation receives session events, as the API reports it after a change.
    public struct Subscription: Hashable, Sendable, Decodable {
        /// The workspace the installation is in.
        public let workspaceID: Whoami.Workspace.ID

        /// The agent's installation in the workspace.
        public let installationID: AgentInstallation.ID

        /// Whether session events are on.
        public let isEnabled: Bool

        /// When session events were turned on.
        public let enabledAt: Date

        /// The API's marker of the moment session events were turned on. Sessions start only for interactions that
        /// happen after it.
        public let enabledAfter: Int

        private enum CodingKeys: String, CodingKey {
            case enabled
            case workspaceID = "workspace_id"
            case installationID = "installation_id"
            case enabledAt = "enabled_at"
            case enabledAfter = "enabled_after_t"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            workspaceID = try container.decode(Whoami.Workspace.ID.self, forKey: .workspaceID)
            installationID = try container.decode(AgentInstallation.ID.self, forKey: .installationID)
            isEnabled = try container.decode(Bool.self, forKey: .enabled)
            enabledAt = try container.decode(Date.self, forKey: .enabledAt)
            enabledAfter = try container.decode(Int.self, forKey: .enabledAfter)
        }
    }
}
