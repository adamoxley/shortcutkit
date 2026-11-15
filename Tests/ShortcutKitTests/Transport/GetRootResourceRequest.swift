import ShortcutKit

struct GetRootResourceRequest: APIRequest {
    typealias Response = TestResource
    var method: HTTPMethod { .get }
    var path: String { "/root-resource" }
    var pathScope: APIRequestPathScope { .baseURL }
}
