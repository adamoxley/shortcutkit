/// The fields one endpoint can order its list by, such as an epic's `updated_at`.
///
/// An endpoint declares one enum of them, with the API's name for each as its raw value. That raw value is the only
/// place the name is written, so a call orders by a typed case and never by a string.
///
/// ```swift
/// enum OrderField: String, OrderableField {
///     case updatedAt = "updated_at"
/// }
/// ```
public protocol OrderableField: RawRepresentable, CaseIterable, Hashable, Sendable where RawValue == String {}
