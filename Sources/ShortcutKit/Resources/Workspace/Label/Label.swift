import Foundation

/// A label, which can be put on stories and epics.
public enum Label {
    /// The identifier of a label. The API's label ids are 64-bit integers.
    public typealias ID = Identifier<Label, Int>

    /// A short form of a label, which other resources embed, such as an epic's labels.
    ///
    /// Every property is required, so a slim label that leaves one out fails to decode, and so does the item that holds
    /// it.
    @Entity(Label.Field.self)
    public struct Slim: Hashable {
        /// The label's identifier.
        public let id: Label.ID

        /// The label's name.
        public let name: String

        /// The address of the label's page on the web.
        public let appURL: URL

        /// The address of the label in the API.
        public let uri: URL

        public init(id: Label.ID, name: String, appURL: URL, uri: URL) {
            self.id = id
            self.name = name
            self.appURL = appURL
            self.uri = uri
        }
    }
}
