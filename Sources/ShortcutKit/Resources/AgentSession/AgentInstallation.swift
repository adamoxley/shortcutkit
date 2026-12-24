import Foundation

/// An agent's installation in a workspace.
///
/// An agent is activated once in each workspace it works in. That installation is what holds the agent's session
/// events setting, and every session an agent has in the workspace belongs to it.
public enum AgentInstallation {
    /// The identifier of an agent's installation in a workspace. The API's installation ids are UUIDs.
    public typealias ID = Identifier<AgentInstallation, UUID>
}
