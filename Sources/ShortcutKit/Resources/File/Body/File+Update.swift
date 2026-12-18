import Foundation

extension File {
    /// The mutations to make to a file's properties. Every field starts as ``Mutation/unchanged``, so only the fields
    /// you set are sent. A file's content cannot be changed.
    ///
    /// This covers every field the V4 update accepts, and no other. The API refuses a name that holds HTML or a web
    /// address, answering 400.
    ///
    /// ```swift
    /// let file = try await client.files(id).update(with: .init(name: .set("Wireframes.png")))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// The file's description, up to 4,096 characters.
        public var description: Mutation<String>

        /// The id the file has in another system, up to 2,048 characters.
        public var externalID: Mutation<String>

        /// The file's name, 1 to 1,024 characters.
        public var name: Mutation<String>

        /// The member recorded as the file's uploader.
        public var uploaderID: Mutation<Member.ID>

        /// The fields whose value is outside the API's limits, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...1_024).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 1,024 characters"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 4_096 {
                fields.append(.init(name: "description", reason: "must be at most 4,096 characters"))
            }

            if case .set(let externalID) = externalID, externalID.unicodeScalars.count > 2_048 {
                fields.append(.init(name: "external_id", reason: "must be at most 2,048 characters"))
            }

            return fields
        }
    }
}
