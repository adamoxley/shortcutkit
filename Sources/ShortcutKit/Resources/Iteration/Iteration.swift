import Foundation

/// An iteration: a period of time in which a team plans and does stories.
public enum Iteration {
    /// The identifier of an iteration. The API's iteration ids are 64-bit integers.
    public typealias ID = Identifier<Iteration, Int>

    /// A short form of an iteration, which other resources embed, such as a story's iterations.
    ///
    /// Every property is required, so a slim iteration that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(Iteration.Field.self)
    public struct Slim: Hashable {
        /// The iteration's identifier.
        public let id: Iteration.ID

        /// The iteration's name.
        public let name: String

        /// The address of the iteration's page on the web.
        public let appURL: URL

        /// The address of the iteration in the API.
        public let uri: URL

        public init(id: Iteration.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }
    }
}
