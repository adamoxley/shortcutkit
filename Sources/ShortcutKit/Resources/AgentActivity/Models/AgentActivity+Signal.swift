import Foundation

extension AgentActivity {
    /// What an activity asks of the person.
    ///
    /// A question can offer buttons or ask the person to sign in, and a prompt can ask the agent to stop. A signal this
    /// version of the SDK does not know decodes to ``unknown(_:)``.
    public enum Signal: Hashable, Sendable {
        /// Buttons for the person to choose from. The text of the one they click is the body of their answer.
        case select([Option])

        /// A sign-in link for the person, for an account the agent needs to connect to.
        case auth(URL)

        /// A person's request that the agent stop the current turn and post a final response or an error.
        case stop

        case unknown(String)

        /// One button of a ``select(_:)``.
        public struct Option: Hashable, Sendable, Decodable {
            /// The text on the button.
            public let label: String

            /// What the answer says when the person clicks it.
            public let value: String

            public init(label: String, value: String) {
                self.label = label
                self.value = value
            }
        }

        /// What goes with a signal: the options of a select or the url of an auth.
        struct Metadata: Decodable {
            let options: [Option]?
            let url: URL?
        }

        /// - Returns: `nil` when `name` is `nil`, because the activity has no signal.
        /// - Throws: ``DecodingError`` when a `select` has no options or an `auth` has no url.
        init?(name: String?, metadata: Metadata?) throws {
            guard let name else {
                return nil
            }

            switch name {
            case "select":
                guard let options = metadata?.options else {
                    throw Self.missing("options", of: name)
                }

                self = .select(options)
            case "auth":
                guard let url = metadata?.url else {
                    throw Self.missing("url", of: name)
                }

                self = .auth(url)
            case "stop": self = .stop
            default: self = .unknown(name)
            }
        }

        private static func missing(_ key: String, of signal: String) -> DecodingError {
            DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "a \(signal) signal has no \(key) in its metadata")
            )
        }
    }
}
