import Foundation

package struct HTTPBody: Sendable {
    let encode: @Sendable () throws -> Data

    package static func json<T: Encodable & Sendable>(
        _ value: T,
        encoder: JSONEncoder = JSONEncoder()
    ) -> HTTPBody {
        HTTPBody { try encoder.encode(value) }
    }

    package static func data(_ data: Data) -> HTTPBody {
        HTTPBody { data }
    }
}
