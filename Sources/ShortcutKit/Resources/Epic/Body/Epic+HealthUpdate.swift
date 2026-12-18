extension Epic.Health {
    /// The mutations to make to a health update of an epic or an objective. Every field starts as
    /// ``Mutation/unchanged``, so only the fields you set are sent.
    ///
    /// This covers every field the V4 update accepts, and no other. Only the author of an update can change it.
    ///
    /// ```swift
    /// let update = try await client.epics(id).health(healthID).update(with: .init(status: .set(.atRisk)))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// How the epic or objective is doing.
        public var status: Mutation<Status>

        /// Text to go with the update.
        public var text: Mutation<String>
    }
}
