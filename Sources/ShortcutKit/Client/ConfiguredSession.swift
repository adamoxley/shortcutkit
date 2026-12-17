import Foundation

/// Sends each request through the configured transport, with the user agent set, the observer told and a failed
/// request tried again as the retry policy allows.
struct ConfiguredSession: HTTPTransport {
    let transport: any HTTPTransport
    let userAgent: String
    let observer: Observer?
    var retry: RetryPolicy = .none

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await send(request) { try await transport.data(for: $0) }
    }

    func upload(
        for request: URLRequest,
        body: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> (Data, URLResponse) {
        try await send(request) { try await transport.upload(for: $0, body: body, progress: progress) }
    }

    /// Sends `request` with `attempt`, as many times as the retry policy allows, telling the observer about each.
    private func send(
        _ request: URLRequest,
        _ attempt: (URLRequest) async throws -> (Data, URLResponse)
    ) async throws -> (Data, URLResponse) {
        guard let url = request.url else {
            throw HTTPClientError.invalidURL
        }

        var request = request
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        var retries = 0

        while true {
            observer?.send(
                .request(
                    method: request.httpMethod ?? "GET",
                    url: url,
                    headers: Redaction.redactedHeaders(request.allHTTPHeaderFields ?? [:])
                ))

            let delay: Duration

            do {
                let result = try await attempt(request)
                let response = result.1 as? HTTPURLResponse
                observer?.send(.response(url: url, status: response?.statusCode ?? 0))

                if let response, let limit = WriteLimit(response: response) {
                    observer?.send(.writeLimit(url: url, limit: limit))
                }

                guard let response, let wait = delayAfter(response, to: request, retry: retries + 1) else {
                    return result
                }

                delay = wait
            } catch {
                observer?.send(.failure(url: url))

                guard let wait = delayAfter(error, to: request, retry: retries + 1) else {
                    throw error
                }

                delay = wait
            }

            retries += 1
            observer?.send(.retry(url: url, attempt: retries, delay: delay))
            try await Task.sleep(for: delay)
        }
    }

    /// How long to wait before trying again after `response`, or `nil` when it isn't to be retried.
    private func delayAfter(_ response: HTTPURLResponse, to request: URLRequest, retry attempt: Int) -> Duration? {
        let status = response.statusCode
        let isRateLimited = status == 429
        let isServerFailure = (500...599).contains(status)

        guard isRateLimited || (isServerFailure && Self.isSafeToRepeat(request)) else {
            return nil
        }

        return retry.delay(forRetry: attempt, retryAfter: Self.retryAfter(in: response))
    }

    /// How long to wait before trying again after `error`, or `nil` when it isn't to be retried.
    private func delayAfter(_ error: Error, to request: URLRequest, retry attempt: Int) -> Duration? {
        guard !error.isCancellation, Self.isSafeToRepeat(request), let urlError = error as? URLError else {
            return nil
        }

        switch urlError.code {
        case .timedOut, .networkConnectionLost, .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed:
            return retry.delay(forRetry: attempt, retryAfter: nil)
        default:
            return nil
        }
    }

    private static func isSafeToRepeat(_ request: URLRequest) -> Bool {
        (request.httpMethod ?? "GET") == "GET"
    }

    /// The `Retry-After` header as a whole number of seconds. A missing header, or one in the date form, gives `nil`.
    private static func retryAfter(in response: HTTPURLResponse) -> Duration? {
        guard
            let value = response.value(forHTTPHeaderField: "Retry-After")?.trimmingCharacters(in: .whitespaces),
            let seconds = Int(value),
            seconds >= 0
        else {
            return nil
        }

        return .seconds(seconds)
    }
}
