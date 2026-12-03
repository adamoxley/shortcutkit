import Foundation

struct BulkUpdateEntityTemplatesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One template's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: EntityTemplate.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue.uuidString.lowercased(), as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let entityTemplates: [Entry]

        enum CodingKeys: String, CodingKey {
            case entityTemplates = "entity_templates"
        }
    }

    let updates: [EntityTemplate.BulkUpdate]
    let fields: Fields<EntityTemplate.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(entityTemplates: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/entity-templates/bulk" }

    /// The page is asked to hold every template updated. The count is already known to be 1 to 100, which is the range
    /// `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
