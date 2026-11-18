/// The fields of one resource that a call can ask the API for, such as an epic's `name` or `owners`.
///
/// A resource declares one case-less enum that holds a ``FieldDescriptor`` for each of its fields, with the API's name
/// and the Swift type of its value. That enum is the only list of names and types: a call asks for some of them, and a
/// model reads the same descriptors, so what is requested and what is decoded cannot drift apart, and a model whose
/// property type differs from the field's type does not compile.
///
/// ```swift
/// enum Field: FieldNamespace {
///     static let id = FieldDescriptor<Field, Epic.ID>("id")
///     static let name = FieldDescriptor<Field, String>("name")
///     static let deadline = FieldDescriptor<Field, Date?>("deadline")  // the API allows null
/// }
/// ```
public protocol FieldNamespace: Sendable {}
