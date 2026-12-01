import Foundation

extension Doc {
    /// A doc to create. The API needs a title and the content; everything else is optional, and a field left `nil` is
    /// left out of the request.
    ///
    /// The title is not optional here although a doc the API returns can have none: the API answers 400 to a null title
    /// on create, as it does in v3. The Shortcut API team confirmed this is intended.
    ///
    /// ```swift
    /// let doc = try await client.docs.create(.init(title: "Runbook", content: "# Steps", contentFormat: .markdown))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The doc's title, 1 to 256 characters.
        public var title: String

        /// The doc's content, in the format of ``contentFormat``.
        public var content: String

        /// The collections to add the new doc to.
        public var collectionIDs: [Collection.ID]?

        /// The format of ``content``. The API treats it as HTML when `nil`.
        public var contentFormat: Doc.ContentFormat?

        /// The doc's description, up to 1,024 characters.
        public var description: String?

        /// The fields whose value is outside the API's limits, so the doc is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...256).contains(title.unicodeScalars.count) {
                fields.append(.init(name: "title", reason: "must be 1 to 256 characters"))
            }

            if let description, description.unicodeScalars.count > 1_024 {
                fields.append(.init(name: "description", reason: "must be at most 1,024 characters"))
            }

            return fields
        }
    }
}
