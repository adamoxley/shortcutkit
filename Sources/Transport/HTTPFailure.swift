import Foundation
import HTTPTypes

/// A response whose status was not a success. It carries what a caller needs to decide what the failure means.
package struct HTTPFailure: Error, Sendable {
    package let status: Int
    package let body: Data
    package let headers: HTTPFields

    package init(status: Int, body: Data, headers: HTTPFields = [:]) {
        self.status = status
        self.body = body
        self.headers = headers
    }
}
