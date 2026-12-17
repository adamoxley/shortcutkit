import Foundation
import ShortcutKit

// A client is bound to one token and one workspace. A new sign-in is a new identity, and a new identity needs a new
// client.

/// The usual way to make a client.
func makeClient(token: String, workspace: String) -> ShortcutClient {
    ShortcutClient(identity: Identity(token: token, workspace: workspace))
}

/// A client that reports each request, response, failure and dropped field. The SDK never logs by itself, so what an
/// event does is up to you. Credentials in a header are already replaced, and a field's value is never included.
func makeObservedClient(token: String, workspace: String) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(
            observer: Observer { event in
                print(event)
            })
    )
}

/// A client that tries a failed request again. `.standard` retries up to twice with a growing, jittered wait. A 429 is
/// retried for every request and waits for `Retry-After`. A server failure or a dropped connection is retried for a
/// `GET` only, because a write may have run. Nothing is retried unless you ask.
func makeRetryingClient(token: String, workspace: String) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(retry: .standard)
    )
}

/// A policy of your own: up to four retries, from a second, and never waiting more than a minute.
func makePatientClient(token: String, workspace: String) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(
            retry: RetryPolicy(maximumRetries: 4, initialDelay: .seconds(1), maximumDelay: .seconds(60)))
    )
}

/// A client whose requests go through a transport of your own, for example to add certificate pinning or to answer
/// from canned data. Anything that conforms to `HTTPTransport` will do, and `URLSession` already does.
func makeClient(token: String, workspace: String, transport: any HTTPTransport) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(transport: transport)
    )
}

/// A client that watches the workspace's write quota. Every API token in a workspace shares one quota of write requests
/// per window, and a response that reaches the limit check says how much is left. A `.writeLimit` event follows the
/// `.response` event of such a response.
func makeQuotaWatchingClient(token: String, workspace: String) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(
            observer: Observer { event in
                if case .writeLimit(_, let limit) = event {
                    print("\(limit.remaining ?? 0) of \(limit.allowance ?? 0) writes left.")
                }
            })
    )
}
