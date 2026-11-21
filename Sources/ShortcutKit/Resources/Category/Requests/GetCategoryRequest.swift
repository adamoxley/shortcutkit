import Foundation

struct GetCategoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Category.ID
    let fields: Fields<Category.Field>

    var method: HTTPMethod { .get }
    var path: String { "/categories/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
