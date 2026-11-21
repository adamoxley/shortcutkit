import Foundation

struct FavoriteCollectionRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Collection.ID
    let fields: Fields<Collection.Field>

    var method: HTTPMethod { .put(nil) }
    var path: String { "/collections/\(id.rawValue.uuidString.lowercased())/favorite" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
