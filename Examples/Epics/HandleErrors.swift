import Foundation
import ShortcutKit

// Every failure is a `ShortcutError`, except being cancelled, which is Swift's `CancellationError`. The SDK never
// retries, signs anyone out or stores anything, so what to do about an error is up to you.

/// A line for each way a call can fail. The switch is exhaustive, so a case added later is a compile error here.
func describe(_ error: any Error) -> String {
    if error is CancellationError {
        return "Cancelled."
    }

    guard let error = error as? ShortcutError else {
        return "Something went wrong."
    }

    switch error {
    case .unauthorized(let identity, _):
        // The token was rejected. `identity` says which sign-in, without exposing the token.
        return "Sign in again. \(identity) was rejected."
    case .forbidden:
        return "This token can't do that in this workspace."
    case .notFound:
        return "That doesn't exist."
    case .validation(let fields, _):
        // Raised before anything is sent when a value is outside a limit, or by the API when it rejects a request.
        let names = fields?.map(\.name).joined(separator: ", ") ?? "the request"
        return "Check \(names)."
    case .rateLimited(let limit, _):
        // `retryAfter` is present only when the response said how long to wait.
        return "Too many requests. Try again in \(limit.retryAfter.map { "\($0)" } ?? "a little while")."
    case .server:
        return "Shortcut had a problem. Try again later."
    case .unexpected(let response):
        return "Unexpected answer (HTTP \(response.status))."
    case .transport(let summary):
        return "The request failed: \(summary)."
    case .decoding(let location):
        return "The answer wasn't what was expected, at \(location)."
    }
}
