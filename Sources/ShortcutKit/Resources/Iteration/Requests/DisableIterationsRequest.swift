import Foundation

struct DisableIterationsRequest: APIRequest {
    typealias Response = Void

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/iterations/enabled" }
}
