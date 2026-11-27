import Foundation

extension Epic.State {
    /// A short form of a state, which other resources embed.
    ///
    /// An epic embeds it as its state, and the workflow embeds it as its default state. An epic state operation returns
    /// it when no shape is given or for ``Shape/slim``.
    ///
    /// Every property is required, so a slim state that leaves one out fails to decode, and so does the epic or page that
    /// holds it.
    @Entity(Epic.State.Field.self)
    public struct Slim: Hashable {
        /// The state's identifier.
        public let id: Epic.State.ID

        /// The state's name, such as "In Progress".
        public let name: String

        /// What type of state it is.
        public let type: Kind

        public init(id: Epic.State.ID, name: String, type: Kind) {
            self.id = id
            self.name = name
            self.type = type
        }
    }
}
