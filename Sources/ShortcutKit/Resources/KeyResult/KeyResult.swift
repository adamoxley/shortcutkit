import Foundation

/// A key result: a measurable target that belongs to an objective. Its models nest here, and `KeyResult.ID`
/// identifies one.
public enum KeyResult {
    /// The identifier of a key result. The API's key result ids are UUIDs.
    public typealias ID = Identifier<KeyResult, UUID>

    /// What a key result measures, from the spec's `type`. It is named `Kind` because `Type` is Swift's metatype.
    public enum Kind: String, Hashable, Sendable, Decodable {
        case percent
        case boolean
        case numeric
    }
}
