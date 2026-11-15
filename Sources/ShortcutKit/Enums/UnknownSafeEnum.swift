/// An enum for a value the API picks from a set that can grow, such as a status.
///
/// Shortcut can add a value at any time. An enum that conforms to this protocol decodes a value it does not know to
/// its `unknown` case, holding the original string, instead of failing, so a new API value does not crash an older
/// build. It encodes back to the same string, so nothing is lost on the way round.
///
/// Conform by giving the enum an `unknown(String)` case and a total `init(rawValue:)` that returns `unknown` for
/// anything else. The protocol supplies `Codable`.
///
/// ```swift
/// enum Status: UnknownSafeEnum {
///     case onTrack
///     case unknown(String)
///
///     init(rawValue: String) {
///         switch rawValue {
///         case "On Track": self = .onTrack
///         default: self = .unknown(rawValue)
///         }
///     }
///
///     var rawValue: String {
///         switch self {
///         case .onTrack: "On Track"
///         case .unknown(let value): value
///         }
///     }
/// }
/// ```
public protocol UnknownSafeEnum: Codable, Hashable, Sendable, RawRepresentable where RawValue == String {
    /// Never fails. A value the enum does not know becomes its `unknown` case.
    init(rawValue: String)
}

extension UnknownSafeEnum {
    public init(from decoder: any Decoder) throws {
        self.init(rawValue: try decoder.singleValueContainer().decode(String.self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
