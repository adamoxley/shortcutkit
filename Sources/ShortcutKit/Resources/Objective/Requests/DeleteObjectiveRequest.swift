import Foundation

struct DeleteObjectiveRequest: APIRequest {
    typealias Response = Void

    let id: Objective.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/objectives/\(id.rawValue)" }
}
