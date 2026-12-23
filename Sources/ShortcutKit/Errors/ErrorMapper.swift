import Foundation
import HTTPTypes

/// Turns what went wrong into a `ShortcutError`, for one identity.
struct ErrorMapper: Sendable {
    let identity: Identity

    /// The error to throw for `error`.
    ///
    /// Being cancelled is not an API failure, so a cancelled task and a cancelled URL request both come out as
    /// Swift's `CancellationError`, never as a `ShortcutError`.
    func map(_ error: Error) -> Error {
        if error.isCancellation {
            return CancellationError()
        }

        if error is ShortcutError {
            return error
        }

        switch error {
        case let failure as HTTPFailure:
            return map(failure)
        case let decoding as DecodingError:
            return ShortcutError.decoding(location: Self.location(of: decoding))
        case let urlError as URLError:
            return ShortcutError.transport(summary: Self.summary(of: urlError))
        case HTTPClientError.invalidURL:
            return ShortcutError.transport(summary: "the request URL was invalid")
        case HTTPClientError.invalidResponse:
            return ShortcutError.transport(summary: "the response was not an HTTP response")
        default:
            return ShortcutError.transport(summary: "the request failed")
        }
    }

    private func map(_ failure: HTTPFailure) -> ShortcutError {
        let response = ShortcutError.Response(
            method: failure.method,
            path: failure.path,
            status: failure.status,
            message: ServerMessage.extract(from: failure.body, token: identity.token),
            restriction: failure.status == 403 ? ErrorBody.restriction(from: failure.body) : nil
        )

        switch failure.status {
        case 401: return .unauthorized(identity: identity.id, response: response)
        case 403: return .forbidden(response)
        case 404: return .notFound(response)
        case 409: return .conflict(response)
        case 400, 422:
            return .validation(fields: ErrorBody.fields(from: failure.body, token: identity.token), response: response)
        case 429:
            let limit = RateLimit(
                retryAfter: Self.retryAfter(in: failure.headers), writeLimit: WriteLimit(headers: failure.headers))

            return .rateLimited(limit, response: response)
        case 500...599: return .server(response)
        default: return .unexpected(response)
        }
    }

    /// The `Retry-After` header as a whole number of seconds. A missing header, or one in the date form, gives `nil`.
    private static func retryAfter(in headers: HTTPFields) -> Duration? {
        guard
            let value = headers[.retryAfter]?.trimmingCharacters(in: .whitespaces),
            let seconds = Int(value),
            seconds >= 0
        else {
            return nil
        }

        return .seconds(seconds)
    }

    private static func summary(of error: URLError) -> String {
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff:
            "there is no network connection"
        case .timedOut:
            "the request timed out"
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            "the host could not be reached"
        case .secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate,
            .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid, .clientCertificateRejected:
            "a secure connection could not be made"
        default:
            "the request failed"
        }
    }

    /// Where decoding failed, as a type and key path. It never includes the payload.
    private static func location(of error: DecodingError) -> String {
        func path(_ context: DecodingError.Context) -> String {
            let keys = context.codingPath.map { $0.intValue.map { "[\($0)]" } ?? ".\($0.stringValue)" }
            return keys.joined()
        }

        switch error {
        case .typeMismatch(let type, let context):
            return "\(type)\(path(context)) had an unexpected type"
        case .valueNotFound(let type, let context):
            return "\(type)\(path(context)) was missing"
        case .keyNotFound(let key, let context):
            return "key \(key.stringValue) was missing at \(path(context))"
        case .dataCorrupted(let context):
            return "the data was corrupted at \(path(context))"
        @unknown default:
            return "the response could not be decoded"
        }
    }
}
