import ShortcutKitTesting
import Testing

extension MockTransport {
    /// A transport that fails the running test for a request nothing in the script matches, even when the code under
    /// test swallows the error.
    convenience init() {
        self.init(onUnscriptedRequest: { Issue.record(Comment(rawValue: $0)) })
    }
}
