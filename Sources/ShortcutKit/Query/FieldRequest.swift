/// Something a call can ask the API for: one field, or several fields read as one value.
public protocol FieldRequest<Field>: Sendable {
    associatedtype Field: FieldNamespace

    /// The API's names for the fields to request.
    var names: [String] { get }
}

extension FieldDescriptor: FieldRequest {
    public var names: [String] { [name] }
}

/// Several fields of a resource, read as one value of a type that makes sense of them together.
///
/// Where the API spreads one idea over fields that only mean something together, such as a key result's `type` and
/// its values, a composite names those fields and builds the value from them. A model declares a property of the
/// value's type, the request asks for every field it reads, and a build that throws fails the decode.
public struct CompositeDescriptor<Field: FieldNamespace, Value: Sendable>: FieldRequest {
    public let names: [String]
    package let read: @Sendable (FieldContainer<Field>) throws -> Value

    /// - Parameters:
    ///   - fields: The fields to read, which must be fields the API does not allow to be null.
    ///   - build: Makes the value from what the fields hold, in order.
    public init<each Raw: Decodable & Sendable>(
        _ fields: repeat FieldDescriptor<Field, each Raw>,
        build: @escaping @Sendable (repeat each Raw) throws -> Value
    ) {
        var names: [String] = []

        for field in repeat each fields {
            names.append(field.name)
        }

        self.names = names
        self.read = { container in
            try build(repeat try container.decode(each fields))
        }
    }
}

extension FieldContainer {
    /// The value a composite builds from its fields.
    public func decode<Value>(_ field: CompositeDescriptor<Field, Value>) throws -> Value {
        try field.read(self)
    }
}
