import Foundation

extension LinkedFile {
    /// A linked file to create. The API needs a name, an integration type and a URL; everything else is optional, and a
    /// field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let file = try await client.linkedFiles.create(
    ///     .init(name: "Design brief", type: "google", url: URL(string: "https://docs.example.test/brief")!)
    /// )
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The linked file's name, 1 to 256 characters.
        public var name: String

        /// The integration type, 1 to 63 characters, such as `google`, `dropbox`, `box`, `onedrive` or `url`.
        public var type: String

        /// The address the file is at, up to 2,048 characters.
        public var url: URL

        /// The content type of the file, up to 128 characters.
        public var contentType: String?

        /// The linked file's description, up to 512 characters.
        public var description: String?

        /// The size of the file.
        public var size: Int?

        /// The address of the file's thumbnail, up to 2,048 characters.
        public var thumbnailURL: URL?

        /// The fields whose value breaks a limit the spec states, so the linked file is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...256).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 256 characters"))
            }

            if !(1...63).contains(type.unicodeScalars.count) {
                fields.append(.init(name: "type", reason: "must be 1 to 63 characters"))
            }

            if !LinkedFile.isWebAddress(url) {
                fields.append(
                    .init(name: "url", reason: "must be an http or https address of at most 2,048 characters"))
            }

            if let contentType, contentType.unicodeScalars.count > 128 {
                fields.append(.init(name: "content_type", reason: "must be at most 128 characters"))
            }

            if let description, description.unicodeScalars.count > 512 {
                fields.append(.init(name: "description", reason: "must be at most 512 characters"))
            }

            if let thumbnailURL, !LinkedFile.isWebAddress(thumbnailURL) {
                fields.append(
                    .init(name: "thumbnail_url", reason: "must be an http or https address of at most 2,048 characters")
                )
            }

            return fields
        }
    }

    /// Whether `url` is what the API accepts for an address: `http` or `https`, and at most 2,048 characters.
    static func isWebAddress(_ url: URL) -> Bool {
        let text = url.absoluteString

        return text.unicodeScalars.count <= 2_048 && (text.hasPrefix("http://") || text.hasPrefix("https://"))
    }
}
