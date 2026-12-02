import Foundation

struct BulkCreateCategoriesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the categories to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let categories: [Category.Create]
    }

    let categories: [Category.Create]
    let fields: Fields<Category.Field>

    var method: HTTPMethod { .post(.json(Body(categories: categories))) }
    var path: String { "/categories/bulk" }

    /// The API answers with a page that holds 10 of the new categories unless asked for more, so the page is asked to
    /// hold every category created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(categories.count))] + fields.queryItems
    }
}
