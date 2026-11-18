/// One field of a resource: the API's name for it, and the type of its value.
///
/// The value type says whether the API allows null. A field the API allows to be null has an optional value type, such
/// as `FieldDescriptor<Field, Date?>`, so a model that reads it into a non-optional property does not compile.
public struct FieldDescriptor<Field: FieldNamespace, Value: Decodable & Sendable>: Sendable, Hashable {
    /// The name the API uses for the field.
    public let name: String

    public init(_ name: String) {
        self.name = name
    }
}
