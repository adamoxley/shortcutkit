import Foundation

/// A story: a unit of work, such as a feature, a bug or a chore.
public enum Story {
    /// The identifier of a story. The API's story ids are 64-bit integers.
    public typealias ID = Identifier<Story, Int>

    /// What kind of work a story is, from the API's `story_type`.
    public enum Kind: String, Hashable, Sendable, Codable, CaseIterable {
        case feature
        case bug
        case chore
    }
}
