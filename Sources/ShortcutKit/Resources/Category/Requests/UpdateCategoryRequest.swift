import Foundation

struct UpdateCategoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Category.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Category.ID
    let update: Category.Update
    let fields: Fields<Category.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/categories/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
