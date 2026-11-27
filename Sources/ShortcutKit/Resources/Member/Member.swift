import Foundation

/// A person in a workspace.
public enum Member {
    /// The identifier of a member. The API's member ids are UUIDs.
    public typealias ID = Identifier<Member, UUID>
}
