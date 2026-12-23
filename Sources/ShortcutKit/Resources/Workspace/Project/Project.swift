import Foundation

/// A project, which groups stories.
public enum Project {
    /// The identifier of a project. The API's project ids are 64-bit integers.
    public typealias ID = Identifier<Project, Int>

    /// A short form of a project, which other resources embed, such as a story's project.
    ///
    /// Every property is required, so a slim project that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(Project.Field.self)
    public struct Slim: Hashable {
        /// The project's identifier.
        public let id: Project.ID

        /// The project's name.
        public let name: String

        /// The address of the project's page on the web.
        public let appURL: URL

        /// The address of the project in the API.
        public let uri: URL

        public init(id: Project.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }
    }
}
