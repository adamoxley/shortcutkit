import Transport

struct DeleteResourceRequest: APIRequest {
    typealias Response = Void
    var method: HTTPMethod { .delete(nil) }
    var path: String { "/resource" }
}
