import Foundation

/// A doc: a page of written content in the workspace, which can be filed in collections.
public enum Doc {
    /// The identifier of a doc. The API's doc ids are UUIDs.
    public typealias ID = Identifier<Doc, UUID>

    /// The format a doc's content is read or written in.
    public enum ContentFormat: String, Sendable, Hashable, Codable {
        /// Markdown. It is what an update takes when no format is sent.
        case markdown

        /// HTML. It is what a create takes when no format is sent.
        case html
    }
}
