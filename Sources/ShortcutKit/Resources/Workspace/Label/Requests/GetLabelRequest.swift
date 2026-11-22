import Foundation

struct GetLabelRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Label.ID
    let fields: Fields<Label.Field>

    var method: HTTPMethod { .get }
    var path: String { "/labels/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
