import Foundation

/// A named view of a resource, such as `Epic.Summary`: the fields it asks the API for, and how it decodes them.
///
/// The conventions every projection follows:
/// - A projection states the `fields` it requests, and a request sends exactly those, so the response holds only what
///   the projection reads.
/// - A property is optional by default, because the V4 spec marks almost nothing as required. It is non-optional only
///   where the spec guarantees the field and a decode failure is accepted, and its doc comment says so.
/// - Optional properties decode with ``Swift/KeyedDecodingContainer/lenient(_:as:)``, so a missing field, a `null` and a
///   value of an unexpected type all give `nil`, and one unexpected value never fails the item or the page around it.
/// - A required property uses `decode`, so its absence or wrong type fails the item. The operation that lists items
///   decides whether that fails the page or is reported for that item alone.
/// - Unknown JSON keys are ignored.
package protocol Projection: Decodable, Sendable {
    /// The API field names this projection requests, such as `id` and `created_at`.
    static var fields: [String] { get }
}

extension Projection {
    /// The `fields` query item a request for this projection sends.
    package static var fieldsQuery: URLQueryItem {
        URLQueryItem(name: "fields", value: fields.joined(separator: ","))
    }
}
