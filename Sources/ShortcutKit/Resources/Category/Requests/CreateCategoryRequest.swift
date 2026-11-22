import Foundation

struct CreateCategoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let category: Category.Create
    let fields: Fields<Category.Field>

    var method: HTTPMethod { .post(.json(category)) }
    var path: String { "/categories" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
