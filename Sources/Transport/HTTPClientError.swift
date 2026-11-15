package enum HTTPClientError: Error, Equatable {
    case missingToken
    case invalidURL
    case unauthorized
    case unexpectedStatusCode(Int)
    case invalidResponse
}
