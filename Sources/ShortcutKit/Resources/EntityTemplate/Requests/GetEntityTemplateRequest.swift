import Foundation

struct GetEntityTemplateRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: EntityTemplate.ID
    let fields: Fields<EntityTemplate.Field>

    var method: HTTPMethod { .get }
    var path: String { "/entity-templates/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
