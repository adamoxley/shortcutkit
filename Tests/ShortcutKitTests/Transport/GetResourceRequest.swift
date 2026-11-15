import Foundation
import HTTPTypes
import Transport

struct GetResourceRequest: APIRequest {
    typealias Response = TestResource
    var method: HTTPMethod { .get }
    var path: String { "/resource" }
    var queryItems: [URLQueryItem]
    var headerFields: HTTPFields

    init(queryItems: [URLQueryItem] = [], extraHeaders: HTTPFields = [:]) {
        self.queryItems = queryItems
        headerFields = extraHeaders
    }
}
