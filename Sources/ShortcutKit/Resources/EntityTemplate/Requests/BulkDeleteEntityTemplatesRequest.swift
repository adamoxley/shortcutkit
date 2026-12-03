import Foundation

struct BulkDeleteEntityTemplatesRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let entityTemplateIDs: [String]

        enum CodingKeys: String, CodingKey {
            case entityTemplateIDs = "entity_template_ids"
        }
    }

    let ids: [EntityTemplate.ID]

    var method: HTTPMethod {
        .delete(.json(Body(entityTemplateIDs: ids.map { $0.rawValue.uuidString.lowercased() })))
    }

    var path: String { "/entity-templates/bulk" }
}
