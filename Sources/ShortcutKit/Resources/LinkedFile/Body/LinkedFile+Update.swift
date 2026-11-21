import Foundation

extension LinkedFile {
    /// The mutations to make to a linked file. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    @UpdateFields
    public struct Update: Sendable {
        /// The linked file's description, up to 512 characters.
        public var description: Mutation<String>

        /// The linked file's name, 1 to 256 characters.
        public var name: Mutation<String>

        /// The address of the file's thumbnail, up to 2,048 characters.
        public var thumbnailURL: Mutation<URL>

        /// The integration type, 1 to 63 characters.
        public var type: Mutation<String>

        /// The address the file is at, up to 2,048 characters.
        public var url: Mutation<URL>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...256).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 256 characters"))
            }

            if case .set(let type) = type, !(1...63).contains(type.unicodeScalars.count) {
                fields.append(.init(name: "type", reason: "must be 1 to 63 characters"))
            }

            if case .set(let url) = url, !LinkedFile.isWebAddress(url) {
                fields.append(
                    .init(name: "url", reason: "must be an http or https address of at most 2,048 characters"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 512 {
                fields.append(.init(name: "description", reason: "must be at most 512 characters"))
            }

            if case .set(let thumbnailURL) = thumbnailURL, !LinkedFile.isWebAddress(thumbnailURL) {
                fields.append(
                    .init(name: "thumbnail_url", reason: "must be an http or https address of at most 2,048 characters")
                )
            }

            return fields
        }
    }
}
