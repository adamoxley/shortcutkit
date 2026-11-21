import Foundation

struct CreateCollectionRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let collection: Collection.Create
    let fields: Fields<Collection.Field>

    var method: HTTPMethod { .post(.json(collection)) }
    var path: String { "/collections" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
