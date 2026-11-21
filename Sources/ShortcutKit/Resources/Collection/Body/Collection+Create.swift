import Foundation

extension Collection {
    /// A collection to create. The API needs a name; the parent is optional, and a field left `nil` is left out of the
    /// request.
    ///
    /// ```swift
    /// let collection = try await client.collections.create(.init(name: "Engineering"))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The collection's name, 1 to 63 characters. The spec's description also says it must be unique.
        public var name: String

        /// The collection to nest the new one under.
        public var parentCollectionID: Collection.ID?

        /// The fields whose value breaks a limit the spec states, so the collection is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            if !(1...63).contains(name.unicodeScalars.count) {
                return [.init(name: "name", reason: "must be 1 to 63 characters")]
            }

            return []
        }
    }
}
