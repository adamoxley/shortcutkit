import Foundation

/// Every item of a list, fetched a page at a time as it is read.
///
/// Iterate it with `for try await`. The first page is fetched when iteration starts, and each later page only once the
/// items before it have been read, so stopping early fetches no more than was needed. It stops when a page has no
/// next cursor. An error on any page is thrown and ends the sequence, and cancelling the task stops it fetching.
///
/// It does not say whether what it produced is the complete list. A ``Page`` describes only itself, and a caller that
/// needs to know decides that itself.
public struct PageSequence<Item: Decodable & Sendable>: AsyncSequence, Sendable {
    public typealias Element = Item

    private let fetch: @Sendable (String?) async throws -> Page<Item>

    /// - Parameter fetch: Fetches the page for a cursor, or the first page when the cursor is `nil`.
    package init(fetch: @escaping @Sendable (String?) async throws -> Page<Item>) {
        self.fetch = fetch
    }

    public func makeAsyncIterator() -> Iterator {
        Iterator(fetch: fetch)
    }

    public struct Iterator: AsyncIteratorProtocol {
        private let fetch: @Sendable (String?) async throws -> Page<Item>
        private var buffer: [Item] = []
        private var index = 0
        private var cursor: String?
        private var finished = false

        fileprivate init(fetch: @escaping @Sendable (String?) async throws -> Page<Item>) {
            self.fetch = fetch
        }

        public mutating func next() async throws -> Item? {
            while true {
                if index < buffer.count {
                    defer { index += 1 }
                    return buffer[index]
                }

                guard !finished else {
                    return nil
                }

                do {
                    try Task.checkCancellation()

                    let requested = cursor
                    let page = try await fetch(requested)

                    guard page.nextCursor == nil || page.nextCursor != requested else {
                        throw ShortcutError.decoding(
                            location: "next_page_url repeated the cursor it was requested with"
                        )
                    }

                    buffer = page.items
                    index = 0
                    cursor = page.nextCursor
                    finished = page.nextCursor == nil
                } catch {
                    finished = true
                    throw error
                }
            }
        }
    }
}

extension PageSequence where Item: Projection {
    /// Every item of the list `request` starts, walking its pages with `client`.
    package init(request: PageRequest<Item>, client: ShortcutClient) {
        self.init { cursor in
            try await client.perform(cursor.map { request.next(cursor: $0) } ?? request)
        }
    }
}
