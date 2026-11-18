/// Reads the fields of one item with the resource's field descriptors, so a model decodes each property from the field
/// that has its name and its type.
///
/// A model written with `@Entity` does this for you. By hand:
///
/// ```swift
/// init(from decoder: any Decoder) throws {
///     let container = try FieldContainer<Member.Field>(decoder)
///
///     id = try container.decode(Member.Field.id)
///     emailAddress = try container.decode(Member.Field.emailAddress)  // the property must be a String?
/// }
/// ```
public struct FieldContainer<Field: FieldNamespace> {
    private struct Key: CodingKey {
        let stringValue: String
        let intValue: Int? = nil

        init(stringValue: String) {
            self.stringValue = stringValue
        }

        init?(intValue: Int) {
            nil
        }
    }

    private let container: KeyedDecodingContainer<Key>

    public init(_ decoder: any Decoder) throws {
        container = try decoder.container(keyedBy: Key.self)
    }

    /// The value of a field the API does not allow to be null. It throws ``ShortcutError/decoding(_:)`` when the field
    /// is missing, null or of an unexpected type.
    public func decode<Value: Decodable & Sendable>(_ field: FieldDescriptor<Field, Value>) throws -> Value {
        try container.decode(Value.self, forKey: Key(stringValue: field.name))
    }

    /// The value of a field the API allows to be null, or `nil` when it is missing or null.
    public func decode<Value: Decodable & Sendable>(_ field: FieldDescriptor<Field, Value?>) throws -> Value? {
        try container.decodeIfPresent(Value.self, forKey: Key(stringValue: field.name))
    }
}
