import Foundation

extension Stories.ByID {
    /// The external links on the story.
    ///
    /// ```swift
    /// for try await link in client.stories(id).externalLinks.all() {
    ///     print(link.value)
    /// }
    /// ```
    ///
    /// The story's own `externalLinks` field, on ``Story/Full``, holds ten at most.
    public var externalLinks: StoryExternalLinks {
        StoryExternalLinks(client: client, story: self.id)
    }

    /// The operations on the external links of one story, from ``Stories/ByID/externalLinks``.
    ///
    /// Every operation returns an ``ExternalLink``, as the API does. An external link has only its address, so there is
    /// no shape to choose: the API takes `fields` here but sends the link's two fields whatever it is given.
    public struct StoryExternalLinks: Sendable {
        let client: ShortcutClient
        let story: Story.ID

        /// One page of the story's external links, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:)``, takes no options.
        ///
        /// - Parameters:
        ///   - limit: How many links a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the links are ordered, by address. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func list(
            limit: Int? = nil,
            order: Order<ExternalLink.OrderField>? = nil
        ) async throws -> Page<ExternalLink> {
            try await client.perform(try firstPage(limit: limit, order: order))
        }

        /// The page of external links that follows one.
        ///
        /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
        public func list(after cursor: String) async throws -> Page<ExternalLink> {
            let first: PageRequest<ExternalLink> = try firstPage(limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// Every external link on the story, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again.
        public func all(
            limit: Int? = nil,
            order: Order<ExternalLink.OrderField>? = nil
        ) -> PageSequence<ExternalLink> {
            do {
                return PageSequence(request: try firstPage(limit: limit, order: order), client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        private func firstPage(
            limit: Int?,
            order: Order<ExternalLink.OrderField>?
        ) throws -> PageRequest<ExternalLink> {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/external-links",
                parameters: parameters,
                fields: nil
            )
        }
    }
}
