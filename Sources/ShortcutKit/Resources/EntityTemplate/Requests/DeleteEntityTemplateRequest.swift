import Foundation

struct DeleteEntityTemplateRequest: APIRequest {
    typealias Response = Void

    let id: EntityTemplate.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/entity-templates/\(id.rawValue)" }
}
