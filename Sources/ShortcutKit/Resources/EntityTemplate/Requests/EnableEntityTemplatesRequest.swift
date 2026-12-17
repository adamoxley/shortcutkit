import Foundation

struct EnableEntityTemplatesRequest: APIRequest {
    typealias Response = Void

    var method: HTTPMethod { .put(nil) }
    var path: String { "/entity-templates/enabled" }
}
