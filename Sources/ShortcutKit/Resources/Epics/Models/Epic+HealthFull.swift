import Foundation

extension Epic.Health {
    /// A health update with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `text`, `objective` and `epic` nullable, so they are the only optional properties. A response
    /// that leaves any other field out fails to decode.
    ///
    /// The request leaves `fields` out, so the API returns every field.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Epic.Health.Field> {
            .all
        }

        /// The update's identifier.
        public let id: Epic.Health.ID

        /// How the epic was doing.
        public let status: Status

        /// The text that came with the update, or `nil` if there was none.
        public let text: String?

        /// The member who made the update.
        public let author: Member.Slim

        /// The objective the update is for, or `nil` when it is not for one.
        public let objective: Objective.Slim?

        /// The epic the update is for, or `nil` when the API does not send it.
        public let epic: Epic.Slim?

        /// When the update was made.
        public let createdAt: Date

        /// When the update was last changed.
        public let updatedAt: Date

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            status = try container.decode(Field.status)
            text = try container.decode(Field.text)
            author = try container.decode(Field.author)
            objective = try container.decode(Field.objective)
            epic = try container.decode(Field.epic)
            createdAt = try container.decode(Field.createdAt)
            updatedAt = try container.decode(Field.updatedAt)
        }
    }
}
