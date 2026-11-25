import Foundation

/// A short list that a resource carries inside itself, such as the owners or stories inside an epic.
///
/// It holds the items the response included and the total number of items there are. The total is independent of how
/// many items are present, so a list card can show "42 stories" and the first two. It has no next cursor, which is what
/// separates it from a ``Page``: an embedded list cannot be walked, only read.
///
/// This type is public because the first projection that uses it, `Epic.Summary`, needs both the counts and the first
/// items. The `list_url` the API also sends is exposed as ``listURL``.
public struct EmbeddedList<Element: Decodable & Sendable>: Decodable, Sendable {
    /// The items the response included.
    public let items: [Element]

    /// How many items there are in all, which can be more than `items.count`. When the response has no total, it is
    /// `items.count`.
    public let total: Int

    /// The address of the full list, or `nil` when the response has none.
    public let listURL: URL?

    private enum CodingKeys: String, CodingKey {
        case items = "entities"
        case total = "total_items"
        case listURL = "list_url"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        items = (try container.decodeIfPresent([Element].self, forKey: .items)) ?? []
        total = container.lenient(.total) ?? items.count
        listURL = container.lenient(.listURL)
    }
}

extension EmbeddedList: Equatable where Element: Equatable {}
