import Foundation

/// A person in a workspace. Its models nest here, and `Member.ID` identifies one.
public enum Member {
    /// The identifier of a member. The API's member ids are UUIDs.
    public typealias ID = Identifier<Member, UUID>
}
