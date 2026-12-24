import Foundation

/// One page of a list.
///
/// A page describes only itself: the items on it, the cursor for the next page if there is one, and the total number
/// of items in the whole list. It has no flag for whether the list is complete. Whether a result assembled from several
/// pages is complete is the caller's question, not something one page can answer.
public struct Page<Item: Decodable & Sendable>: Decodable, Sendable {
    /// The items on this page.
    public let items: [Item]

    /// The cursor that asks for the next page, or `nil` on the last page.
    public let nextCursor: String?

    /// How many items there are across all pages, when the response says.
    public let total: Int?

    private enum CodingKeys: String, CodingKey {
        case items = "entities"
        case changes
        case data
        case nextCursor = "next_cursor"
        case total = "total_items"
        case nextPageURL = "next_page_url"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // A story's history names its list `changes` and the agent session lists name theirs `data`. Every other list
        // names it `entities`.
        if let entities = try container.decodeIfPresent([Item].self, forKey: .items) {
            items = entities
        } else if let changes = try container.decodeIfPresent([Item].self, forKey: .changes) {
            items = changes
        } else {
            items = try container.decodeIfPresent([Item].self, forKey: .data) ?? []
        }
        total = container.lenient(.total)
        nextCursor = try Self.cursor(in: container)
    }

    /// The `cursor` query item of `next_page_url`, which is absent on the last page.
    ///
    /// Reading the cursor from that URL is unverified until a recorded response confirms it. If a next page is
    /// announced but no cursor can be read from it, this fails and does not return `nil`, so a list is never quietly
    /// cut short.
    private static func cursor(in container: KeyedDecodingContainer<CodingKeys>) throws -> String? {
        // The agent session lists give the cursor itself, in `next_cursor`, and have no `next_page_url`.
        if let cursor = try container.decodeIfPresent(String.self, forKey: .nextCursor) {
            return cursor
        }

        guard let urlString = try container.decodeIfPresent(String.self, forKey: .nextPageURL) else {
            return nil
        }

        guard
            let components = URLComponents(string: urlString),
            let cursor = components.queryItems?.first(where: { $0.name == "cursor" })?.value,
            !cursor.isEmpty
        else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: container.codingPath + [CodingKeys.nextPageURL],
                    debugDescription: "next_page_url has no cursor, so the next page cannot be requested"
                )
            )
        }

        return cursor
    }
}

extension Page: Equatable where Item: Equatable {}
