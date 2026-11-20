import Foundation

struct CreateLabelRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let label: Label.Create
    let fields: Fields<Label.Field>

    var method: HTTPMethod { .post(.json(label)) }
    var path: String { "/labels" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
