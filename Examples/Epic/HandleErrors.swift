import Foundation
import ShortcutKit

// API and transport failures are `ShortcutError` cases. Task cancellation throws `CancellationError`.
// The SDK leaves retry and recovery decisions to the caller.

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
        // `identity` identifies the request without exposing the API token.
        return "API token rejected for \(identity)."
    case .forbidden:
        return "This token can't do that in this workspace."
    case .notFound:
        return "That doesn't exist."
    case .conflict(let response):
        // The request was valid and what it changes is in a state that refuses it, and `message` says why.
        guard let message = response.message else {
            return "That can't be changed right now."
        }

        return message
    case .validation(let fields, _):
        // Raised before anything is sent when a value is outside a limit, or by the API when it rejects a request.
        guard let fields else {
            return "Check the request."
        }

        return "Check \(fields.map(\.name).joined(separator: ", "))."
    case .rateLimited(let limit, _):
        // `retryAfter` is present only when the response said how long to wait.
        guard let retryAfter = limit.retryAfter else {
            return "Too many requests."
        }
        // `writeLimit` is the workspace's shared write quota, when the response carried it. At zero remaining, every
        // request with the workspace's tokens is refused, reads included, until `recoversIn` has passed (`write.recoversIn`).
        if let write = limit.writeLimit, write.isExhausted {
            return "The workspace is out of writes. Retry after \(retryAfter)."
        }
        return "Too many requests. Retry after \(retryAfter)."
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
