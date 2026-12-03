import Foundation

struct GetKeyResultRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: KeyResult.ID
    let fields: Fields<KeyResult.Field>

    var method: HTTPMethod { .get }

    /// The id is sent in lower case, as the API writes it.
    var path: String { "/key-results/\(id.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
