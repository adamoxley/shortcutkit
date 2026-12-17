import Foundation

struct EnableIterationsRequest: APIRequest {
    typealias Response = Void

    var method: HTTPMethod { .put(nil) }
    var path: String { "/iterations/enabled" }
}
