import Foundation

/// A value as the API sends it: the key result's `type` says which of `boolean_value` and `numeric_value` is there.
///
/// ``KeyResult/Measure`` reads it, so it is not part of the SDK's public models.
struct KeyResultValue: Decodable, Sendable {
    let createdAt: Date
    let creator: Member.Slim
    let booleanValue: Bool?
    let numericValue: String?

    private enum CodingKeys: String, CodingKey {
        case createdAt = "created_at"
        case creator
        case booleanValue = "boolean_value"
        case numericValue = "numeric_value"
    }
}
