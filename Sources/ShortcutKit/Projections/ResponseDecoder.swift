import Foundation

/// The decoder every response is read with.
package enum ResponseDecoder {
    /// A JSON decoder that reads a date as ISO 8601, with or without fractional seconds.
    ///
    /// Which form each field uses is unverified, so both are accepted until recorded responses settle it per field.
    package static func make() -> JSONDecoder {
        let decoder = JSONDecoder()

        decoder.dateDecodingStrategy = .custom { decoder in
            let string = try decoder.singleValueContainer().decode(String.self)

            for style in [Date.ISO8601FormatStyle(includingFractionalSeconds: true), Date.ISO8601FormatStyle()] {
                if let date = try? style.parse(string) {
                    return date
                }
            }

            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath, debugDescription: "Expected an ISO 8601 date")
            )
        }

        return decoder
    }
}
