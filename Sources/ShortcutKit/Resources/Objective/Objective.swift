import Foundation

/// An objective: a goal the workspace works toward, which epics contribute to.
public enum Objective {
    /// The identifier of an objective. The API's objective ids are 64-bit integers.
    public typealias ID = Identifier<Objective, Int>

    /// A short form of an objective, which other resources embed, such as an epic's objectives.
    ///
    /// Every property is required, so a slim objective that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(Objective.Field.self)
    public struct Slim: Hashable {
        /// The objective's identifier.
        public let id: Objective.ID

        /// The objective's name.
        public let name: String

        /// The address of the objective's page on the web.
        public let appURL: URL

        /// The address of the objective in the API.
        public let uri: URL

        public init(id: Objective.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }
    }
}
