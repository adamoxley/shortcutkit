import Foundation

struct BulkCreateEntityTemplatesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the templates to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let entityTemplates: [EntityTemplate.Create]

        enum CodingKeys: String, CodingKey {
            case entityTemplates = "entity_templates"
        }
    }

    let templates: [EntityTemplate.Create]
    let fields: Fields<EntityTemplate.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(entityTemplates: templates), encoder: encoder))
    }

    var path: String { "/entity-templates/bulk" }

    /// The API answers with a page that holds 10 of the new templates unless asked for more, so the page is asked to
    /// hold every template created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(templates.count))] + fields.queryItems
    }
}
