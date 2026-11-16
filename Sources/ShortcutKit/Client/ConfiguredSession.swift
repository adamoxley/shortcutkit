import Foundation

/// Sends each request through the configured transport, with the user agent set and the observer told.
struct ConfiguredSession: HTTPTransport {
    let transport: any HTTPTransport
    let userAgent: String
    let observer: Observer?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        guard let url = request.url else {
            throw HTTPClientError.invalidURL
        }

        var request = request
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        observer?.send(
            .request(
                method: request.httpMethod ?? "GET",
                url: url,
                headers: Redaction.redactedHeaders(request.allHTTPHeaderFields ?? [:])
            ))

        do {
            let result = try await transport.data(for: request)
            let status = (result.1 as? HTTPURLResponse)?.statusCode ?? 0
            observer?.send(.response(url: url, status: status))

            return result
        } catch {
            observer?.send(.failure(url: url))
            throw error
        }
    }
}
