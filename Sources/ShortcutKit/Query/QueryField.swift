/// The fields of one resource that a call can ask the API for, such as an epic's `name` or `owners`.
///
/// A resource declares one enum of its fields, with the API's name for each as its raw value. That enum is the only
/// list of names: a model declares which of them it needs, and reads the same keys, so what is requested and
/// what is decoded cannot drift apart.
///
/// ```swift
/// enum Field: String, QueryField {
///     case id, name, description
///     case epicState = "epic_state"
/// }
/// ```
public protocol QueryField: RawRepresentable, CaseIterable, Hashable, Sendable where RawValue == String {}
