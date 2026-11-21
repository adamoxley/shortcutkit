import Foundation

struct GetCollectionRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Collection.ID
    let fields: Fields<Collection.Field>

    var method: HTTPMethod { .get }
    var path: String { "/collections/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
