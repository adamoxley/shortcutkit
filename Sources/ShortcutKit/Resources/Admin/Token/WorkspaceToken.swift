import Foundation

/// An API token of the workspace, as the admin endpoints list it.
public enum WorkspaceToken {
    /// The identifier of a workspace token. The API's token ids are UUIDs.
    public typealias ID = Identifier<WorkspaceToken, UUID>
}
