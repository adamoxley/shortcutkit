import Foundation

package struct HTTPBody: Sendable {
    let encode: @Sendable () throws -> Data

    /// A JSON body with its keys in sorted order at every level, so the same value always encodes to the same bytes.
    ///
    /// `JSONEncoder` writes keys in the order of the dictionary it builds, which changes from one run to the next.
    package static func json<T: Encodable & Sendable>(
        _ value: T,
        encoder: JSONEncoder = JSONEncoder()
    ) -> HTTPBody {
        encoder.outputFormatting.insert(.sortedKeys)

        return HTTPBody { try encoder.encode(value) }
    }

    package static func data(_ data: Data) -> HTTPBody {
        HTTPBody { data }
    }
}
