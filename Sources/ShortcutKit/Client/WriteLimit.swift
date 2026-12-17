import Foundation
import HTTPTypes

/// What the API says about the workspace's write limit, from the `RateLimit-Policy` and `RateLimit` headers.
///
/// Every API token in a workspace shares one write limit: `allowance` writes in each `window`. A response says how much
/// of it is left. While `remaining` is `0` the API refuses every request made with the workspace's tokens, reads
/// included, until the count starts to rise again after `recoversIn`.
///
/// ```swift
/// let observer = Observer { event in
///     if case .writeLimit(_, let limit) = event, limit.isExhausted {
///         print("Writes are used up, for \(limit.recoversIn ?? .zero) more")
///     }
/// }
/// ```
///
/// The API sends the headers on responses to API token requests that reach its limit check, so a response can have
/// only one of them, or neither, for example a 401 or a 403. A value that is missing is `nil`.
public struct WriteLimit: Sendable, Equatable {
    /// How many write requests the workspace may make in each ``window``, the `q` of `RateLimit-Policy`.
    public let allowance: Int?

    /// How long one window of the limit lasts, the `w` of `RateLimit-Policy`.
    public let window: Duration?

    /// How many more write requests the workspace may make, the `a` of `RateLimit`.
    public let remaining: Int?

    /// How long until ``remaining`` starts to rise, the `w` of `RateLimit`.
    public let recoversIn: Duration?

    public init(allowance: Int? = nil, window: Duration? = nil, remaining: Int? = nil, recoversIn: Duration? = nil) {
        self.allowance = allowance
        self.window = window
        self.remaining = remaining
        self.recoversIn = recoversIn
    }

    /// Whether the workspace has no write requests left, so the API refuses every request until ``recoversIn``.
    public var isExhausted: Bool {
        remaining == 0
    }

    /// Reads the two headers, or returns `nil` when neither holds a value the SDK understands.
    ///
    /// Each header looks like `"workspace-writes";a=150;w=42`: a name, then parameters.
    package init?(policy: String?, status: String?) {
        let policy = policy.flatMap(Self.parameters)
        let status = status.flatMap(Self.parameters)

        let allowance = policy?["q"]
        let window = policy?["w"]
        let remaining = status?["a"]
        let recoversIn = status?["w"]

        guard allowance != nil || window != nil || remaining != nil || recoversIn != nil else {
            return nil
        }

        self.init(
            allowance: allowance,
            window: window.map { .seconds($0) },
            remaining: remaining,
            recoversIn: recoversIn.map { .seconds($0) })
    }

    package init?(headers: HTTPFields) {
        self.init(
            policy: headers[Self.policyName],
            status: headers[Self.statusName])
    }

    package init?(response: HTTPURLResponse) {
        self.init(
            policy: response.value(forHTTPHeaderField: "RateLimit-Policy"),
            status: response.value(forHTTPHeaderField: "RateLimit"))
    }

    private static let policyName = HTTPField.Name("RateLimit-Policy")!
    private static let statusName = HTTPField.Name("RateLimit")!

    /// The whole-number parameters of the `workspace-writes` entry of a header, such as `["a": 150, "w": 42]`.
    private static func parameters(of header: String) -> [String: Int]? {
        for entry in header.split(separator: ",") {
            let parts = entry.split(separator: ";").map { $0.trimmingCharacters(in: .whitespaces) }

            guard parts.first == "\"workspace-writes\"" else {
                continue
            }

            var values: [String: Int] = [:]

            for part in parts.dropFirst() {
                let pair = part.split(separator: "=", maxSplits: 1).map(String.init)

                if pair.count == 2, let number = Int(pair[1]), number >= 0 {
                    values[pair[0]] = number
                }
            }

            return values
        }

        return nil
    }
}
