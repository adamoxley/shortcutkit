import Foundation

extension Epic.Health {
    /// The API's `HealthSlim`: an identifier, a status, and when the update was made and last changed.
    ///
    /// An epic embeds it as its health updates, and a health operation returns it when no shape is given or for
    /// ``Shape/slim``.
    ///
    /// The V4 spec requires every one of these on `HealthSlim`, so they are read strictly. A slim health update that
    /// leaves one out fails to decode, and so does the epic or page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Epic.Health.Field> {
            Fields(Field.status, Field.createdAt, Field.updatedAt)
        }

        /// The update's identifier.
        public let id: Epic.Health.ID

        /// How the epic was doing.
        public let status: Status

        /// When the update was made.
        public let createdAt: Date

        /// When the update was last changed.
        public let updatedAt: Date

        public init(id: Epic.Health.ID, status: Status, createdAt: Date, updatedAt: Date) {
            self.id = id
            self.status = status
            self.createdAt = createdAt
            self.updatedAt = updatedAt
        }

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            status = try container.decode(Field.status)
            createdAt = try container.decode(Field.createdAt)
            updatedAt = try container.decode(Field.updatedAt)
        }
    }
}
