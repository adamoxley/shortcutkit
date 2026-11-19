import Foundation

extension KeyResult {
    /// A key result with every field the API describes.
    ///
    /// The V4 spec allows none of them to be null, so none is optional, and a response that leaves one out fails to
    /// decode. The three values (initial, current and target) are in ``measure`` and not separate properties, because
    /// their type depends on ``type``.
    ///
    /// The request names every field in ``KeyResult/Field``.
    @Entity(KeyResult.Field.self)
    public struct Full: Hashable {
        /// The key result's identifier.
        public let id: KeyResult.ID

        /// The key result's name.
        public let name: String

        /// What the key result measures.
        public let type: Kind

        /// A percentage, 0 to 100, towards the target value.
        public let progress: Int

        /// The objective the key result belongs to.
        public let objective: Objective.Slim

        /// The initial, current and target value, in the type that ``type`` says.
        public let measure: Measure

        /// When the key result was created.
        public let createdAt: Date

        /// When the key result was last updated.
        public let updatedAt: Date

        /// The address of the key result in the API.
        public let uri: URL

        public init(
            id: KeyResult.ID,
            name: String,
            type: Kind,
            progress: Int,
            objective: Objective.Slim,
            measure: Measure,
            createdAt: Date,
            updatedAt: Date,
            uri: URL
        ) {
            self.id = id
            self.name = name
            self.type = type
            self.progress = progress
            self.objective = objective
            self.measure = measure
            self.createdAt = createdAt
            self.updatedAt = updatedAt
            self.uri = uri
        }
    }
}
