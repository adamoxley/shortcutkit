import Foundation

struct DeleteProjectRequest: APIRequest {
    typealias Response = Void

    let id: Project.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/projects/\(id.rawValue)" }
}
