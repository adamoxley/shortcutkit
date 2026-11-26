import Foundation

/// An external link on a story: the address of a page elsewhere, such as an issue in another tool.
///
/// Other resources embed it, such as a story's external links.
public struct ExternalLink: Decodable, Sendable, Hashable {
    /// The address the link points to.
    public let value: URL

    public init(value: URL) {
        self.value = value
    }
}
