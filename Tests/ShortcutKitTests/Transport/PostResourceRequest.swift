import ShortcutKit

struct PostResourceRequest: APIRequest {
    typealias Response = Void
    var method: HTTPMethod { .post(body) }
    var path: String { "/resource" }
    let body: HTTPBody?
}
