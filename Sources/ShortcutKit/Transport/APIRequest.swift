import Foundation
import HTTPTypes

package protocol APIRequest<Response>: Sendable {
    associatedtype Response
    var method: HTTPMethod { get }
    var path: String { get }
    var pathScope: APIRequestPathScope { get }
    var queryItems: [URLQueryItem] { get }
    var headerFields: HTTPFields { get }
    var requestedFields: RequestedFields? { get }
}

extension APIRequest {
    package var pathScope: APIRequestPathScope { .scoped }
    package var queryItems: [URLQueryItem] { [] }
    package var headerFields: HTTPFields { [:] }
    package var requestedFields: RequestedFields? { nil }
}
