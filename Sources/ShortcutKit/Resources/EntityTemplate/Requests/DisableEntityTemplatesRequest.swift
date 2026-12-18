import Foundation

struct DisableEntityTemplatesRequest: APIRequest {
    typealias Response = Void

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/entity-templates/enabled" }
}
