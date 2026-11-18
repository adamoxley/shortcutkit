import Foundation

extension Epic.Workflow {
    /// The epic workflow with every field the API describes. None is optional, because the V4 spec allows null for
    /// none of them. A response that leaves any field out fails to decode.
    ///
    /// The workflow has no slim form in the API. The request leaves `fields` out, so the API returns every field. The
    /// embedded `states` list holds the first few states only: read its total for the count, and list the states with
    /// ``EpicWorkflow/states`` for all of them.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Epic.Workflow.Field> {
            .all
        }

        /// The workflow's identifier.
        public let id: Epic.Workflow.ID

        /// The state a new epic starts in.
        public let defaultEpicState: Epic.State.Slim

        /// The workflow's states.
        public let epicStates: EmbeddedList<Epic.State.Full>

        /// When the workflow was created.
        public let createdAt: Date

        /// When the workflow last changed.
        public let updatedAt: Date

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            defaultEpicState = try container.decode(Field.defaultEpicState)
            epicStates = try container.decode(Field.epicStates)
            createdAt = try container.decode(Field.createdAt)
            updatedAt = try container.decode(Field.updatedAt)
        }
    }
}
