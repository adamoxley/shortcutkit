import Foundation

struct UpdateEntityTemplateRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: EntityTemplate.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: EntityTemplate.ID
    let update: EntityTemplate.Update
    let fields: Fields<EntityTemplate.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(update: update), encoder: encoder))
    }
    var path: String { "/entity-templates/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
