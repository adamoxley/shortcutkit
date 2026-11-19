extension Epic.Health {
    /// A health update to post to an epic. The API takes a status, and text to go with it.
    ///
    /// ```swift
    /// let update = try await client.epics(id).health.create(.init(status: .onTrack, text: "Back on schedule."))
    /// ```
    public struct Create: Encodable, Sendable {
        /// How the epic is doing.
        public var status: Status

        /// Text to go with the update, or `nil` for none. It is left out of the request when `nil`.
        public var text: String?

        public init(status: Status, text: String? = nil) {
            self.status = status
            self.text = text
        }
    }
}
