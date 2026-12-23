import Foundation

extension AgentSession {
    /// A link an agent attached to a session, such as the pull request it opened.
    public struct ExternalURL: Hashable, Sendable, Decodable {
        /// The text the link is shown with.
        public let label: String

        /// Where the link goes.
        public let url: URL

        public init(label: String, url: URL) {
            self.label = label
            self.url = url
        }
    }
}
