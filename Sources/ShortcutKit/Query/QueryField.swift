/// The fields of one resource that a call can ask the API for, such as an epic's `name` or `owners`.
///
/// A resource declares one enum of its fields, with the API's name for each as its raw value. That enum is the only
/// list of names: a call asks for a selection of them, and the model reads the same keys, so what is requested and
/// what is decoded cannot drift apart.
///
/// ```swift
/// enum Field: String, QueryField {
///     case id, name, description
///     case state = "epic_state"
/// }
/// ```
public protocol QueryField: RawRepresentable, CaseIterable, Hashable, Sendable where RawValue == String {}
