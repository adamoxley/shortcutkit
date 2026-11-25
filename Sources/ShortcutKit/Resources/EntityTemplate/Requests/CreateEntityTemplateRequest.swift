import Foundation

struct CreateEntityTemplateRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let template: EntityTemplate.Create
    let fields: Fields<EntityTemplate.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(template, encoder: encoder))
    }

    var path: String { "/entity-templates" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
