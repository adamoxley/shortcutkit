import Foundation

extension Epic.State {
    /// A workflow state with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `color` nullable, so it is the only optional property. A response that leaves any other field
    /// out fails to decode. Its ``type`` is unknown-safe.
    ///
    /// The request leaves `fields` out, so the API returns every field.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Epic.State.Field> {
            .all
        }

        /// The state's identifier.
        public let id: Epic.State.ID

        /// The state's name, such as "In Progress".
        public let name: String

        /// The state's description.
        public let description: String

        /// The state's colour as the API gives it, or `nil` if it has none.
        public let color: String?

        /// Where the state sits in the workflow.
        public let position: Int

        /// What type of state it is.
        public let type: Kind

        /// When the state was created.
        public let createdAt: Date

        /// When the state last changed.
        public let updatedAt: Date

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            name = try container.decode(Field.name)
            description = try container.decode(Field.description)
            color = try container.decode(Field.color)
            position = try container.decode(Field.position)
            type = try container.decode(Field.type)
            createdAt = try container.decode(Field.createdAt)
            updatedAt = try container.decode(Field.updatedAt)
        }
    }
}
