import Foundation

/// A typed identifier: a raw value that belongs to one kind of resource.
///
/// Every resource's identifier is this one generic type, specialised for the resource, so there is one choice for the
/// whole package: a phantom-typed generic, not a struct per resource. `Epic.ID` is `Identifier<Epic, Int>` and
/// `Story.ID` is `Identifier<Story, Int>`. They are different types that wrap the same kind of value, so passing an
/// `Epic.ID` where a `Story.ID` is expected does not compile. An identifier is never an alias of its raw type.
///
/// It decodes from and encodes to the bare raw JSON value, such as `12`. A UUID is encoded in lower case, as the API
/// writes it.
public struct Identifier<Resource, RawValue: Hashable & Codable & Sendable>: Hashable, Sendable, Codable,
    CustomStringConvertible {
    /// The value the API uses, such as the integer `12`.
    public let rawValue: RawValue

    /// - Parameter rawValue: The value the API uses for this resource.
    public init(_ rawValue: RawValue) {
        self.rawValue = rawValue
    }

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(RawValue.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        // Foundation writes a UUID in capitals, and the API writes its ids in lower case. An id is sent back as the
        // API wrote it, so what is sent matches what was received.
        if let uuid = rawValue as? UUID {
            try container.encode(uuid.uuidString.lowercased())
        } else {
            try container.encode(rawValue)
        }
    }

    public var description: String {
        "\(rawValue)"
    }
}
