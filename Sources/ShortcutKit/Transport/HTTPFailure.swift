import Foundation
import HTTPTypes

/// A response whose status was not a success. It carries what a caller needs to decide what the failure means.
package struct HTTPFailure: Error, Sendable {
    package let method: String
    package let path: String
    package let status: Int
    package let body: Data
    package let headers: HTTPFields

    /// - Parameters:
    ///   - method: The HTTP method of the request that failed.
    ///   - path: The path of that request, without its query.
    package init(method: String, path: String, status: Int, body: Data, headers: HTTPFields = [:]) {
        self.method = method
        self.path = path
        self.status = status
        self.body = body
        self.headers = headers
    }
}
