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

/// A client whose requests go through a transport of your own, for example to add certificate pinning or to answer
/// from canned data. Anything that conforms to `HTTPTransport` will do, and `URLSession` already does.
func makeClient(token: String, workspace: String, transport: any HTTPTransport) -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: token, workspace: workspace),
        configuration: Configuration(transport: transport)
    )
}
