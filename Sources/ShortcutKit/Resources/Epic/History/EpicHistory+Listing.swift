import Foundation

extension EpicHistory {
    /// A list of epic changes, paged by cursor: one epic's history, or the history of up to 100 epics at once.
    ///
    /// ```swift
    /// let one = client.epics(id).history
    /// let many = client.epics.history(of: ids)
    /// ```
    ///
    /// `attributes` keeps only the changes to those attributes. The API accepts it alongside a cursor, so a later page
    /// takes it again, with the same value as the first.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String
        let ids: [Epic.ID]?

        /// One page of changes, the first or a later one.
        ///
        /// - Parameters:
        ///   - limit: How many changes a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
        ///   - order: Whether the oldest or the newest changes come first. The API's default is oldest first.
        ///   - attributes: Keep only changes to these attributes. An empty list throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
        public func list(
            limit: Int? = nil,
            order: SortDirection? = nil,
            attributes: [Attribute]? = nil
        ) async throws -> Page<Change> {
            try await client.perform(try firstPage(limit: limit, order: order, attributes: attributes))
        }

        /// The page of changes that follows one.
        ///
        /// A later page takes no options: the API rejects a cursor sent with any parameter but `fields`, and the cursor
        /// already stands for the first page's limit and order. Pass the `attributes` the first page used.
        public func list(after cursor: String, attributes: [Attribute]? = nil) async throws -> Page<Change> {
            let first: PageRequest<Change> = try firstPage(limit: nil, order: nil, attributes: attributes)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// Every change, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `attributes`.
        public func all(
            limit: Int? = nil,
            order: SortDirection? = nil,
            attributes: [Attribute]? = nil
        ) -> PageSequence<Change> {
            do {
                let request: PageRequest<Change> = try firstPage(limit: limit, order: order, attributes: attributes)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        private func firstPage(
            limit: Int?,
            order: SortDirection?,
            attributes: [Attribute]?
        ) throws -> PageRequest<Change> {
            var parameters: [URLQueryItem] = []

            if let ids {
                guard (1...100).contains(ids.count) else {
                    throw ShortcutError.validation(
                        fields: [.init(name: "ids", reason: "must be 1 to 100 epics")], response: nil)
                }

                parameters.append(
                    URLQueryItem(name: "ids", value: ids.map { String($0.rawValue) }.joined(separator: ",")))
            }

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters.append(URLQueryItem(name: "order_dir", value: order.rawValue))
            }

            var fields: URLQueryItem?

            if let attributes {
                guard !attributes.isEmpty else {
                    throw ShortcutError.validation(
                        fields: [.init(name: "fields", reason: "must not be empty")], response: nil)
                }

                fields = URLQueryItem(name: "fields", value: attributes.map(\.rawValue).joined(separator: ","))
            }

            return PageRequest(path: path, parameters: parameters, fields: fields)
        }
    }
}

extension Epics.ByID {
    /// The epic's history. See ``EpicHistory/Listing``.
    public var history: EpicHistory.Listing {
        EpicHistory.Listing(client: client, path: "/epics/\(self.id.rawValue)/history", ids: nil)
    }
}

extension Epics {
    /// The history of up to 100 epics at once. See ``EpicHistory/Listing``.
    ///
    /// Asking for many epics in one request is far fewer calls than asking for each epic's history in turn. A list
    /// of none, or of more than 100, throws ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///
    /// The API allows 100, but in the sandbox a request for 70 or more epics took about 30 seconds and then answered
    /// 500, while 65 answered 200 after the same wait. Ask for fewer at a time when the history is long.
    public func history(of ids: [Epic.ID]) -> EpicHistory.Listing {
        EpicHistory.Listing(client: client, path: "/epics/history", ids: ids)
    }
}
