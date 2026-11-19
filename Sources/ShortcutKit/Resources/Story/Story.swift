import Foundation

/// A story. Its models nest here, and `Story.ID` identifies one.
public enum Story {
    /// The identifier of a story. The API's story ids are 64-bit integers.
    public typealias ID = Identifier<Story, Int>

    /// What kind of work a story is, from the spec's `story_type`.
    public enum Kind: String, Hashable, Sendable, Decodable {
        case feature
        case bug
        case chore
    }
}
