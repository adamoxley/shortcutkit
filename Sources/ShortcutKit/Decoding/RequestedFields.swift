import Foundation

/// Which fields a request asked for, so decoding can tell a field that went missing from one never asked for.
///
/// The client sets it around each decode, the way it sets the drop sink. A model decoding with
/// ``Swift/KeyedDecodingContainer/lenient(_:nullable:as:)`` reports a requested field that is missing, or null where
/// the spec does not allow null. It only does so for the item the request is about, which sits at `rootDepth` in the
/// response: an entity embedded in it, such as an epic's owner, is not checked against the epic's fields.
package struct RequestedFields: Sendable {
    /// What the request asked for, or `nil` when it left `fields` out and so asked for every field.
    package let names: Set<String>?

    /// How deep the requested item sits in the response: 1 for `{"entity": {...}}`, 2 for `{"entities": [{...}]}`.
    package let rootDepth: Int

    @TaskLocal package static var current: RequestedFields?

    package init(names: [String]?, rootDepth: Int) {
        self.names = names.map(Set.init)
        self.rootDepth = rootDepth
    }

    /// The fields of one entity, as in `{"entity": {...}}`.
    package static func entity<Field: QueryField>(_ fields: Fields<Field>) -> RequestedFields {
        RequestedFields(names: fields.names, rootDepth: 1)
    }

    /// The fields of each item of a page, as in `{"entities": [{...}]}`.
    package static func page(_ fields: URLQueryItem?) -> RequestedFields {
        RequestedFields(names: fields?.value?.split(separator: ",").map(String.init), rootDepth: 2)
    }

    /// Whether `key`, read at `depth`, is a field of the requested item that was asked for.
    package func asksFor(_ key: String, at depth: Int) -> Bool {
        depth == rootDepth && (names?.contains(key) ?? true)
    }
}
