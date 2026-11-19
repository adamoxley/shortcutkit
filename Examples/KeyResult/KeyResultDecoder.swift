import Foundation

/// The examples read sample responses, so they decode them themselves. The client does this for a real response.
func keyResultDecoder() -> JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return decoder
}
