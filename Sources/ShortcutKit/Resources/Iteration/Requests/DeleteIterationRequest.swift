import Foundation

struct DeleteIterationRequest: APIRequest {
    typealias Response = Void

    let id: Iteration.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/iterations/\(id.rawValue)" }
}
