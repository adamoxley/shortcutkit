extension Doc {
    /// A filter of a doc search: words to find in a title, or one of the flags `archived`, `createdByMe` and
    /// `followedByMe`. Pass them to ``Docs/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.docs.search(.words("runbook"), .archived, .not(.createdByMe))
    /// ```
    ///
    /// A doc search finds docs by the words of their title, and narrows by the flags. The API takes the flags as
    /// parameters of the request and not as terms of the query, so the SDK sends them that way, and `.not(.archived)`
    /// is sent as `archived=false`. The words are `.text` and `.words`, which every search filter has. Every word must
    /// be in the title, in any order.
    ///
    /// Four things throw ``ShortcutError/validation(fields:response:)`` before anything is sent: no words, because the
    /// API requires some; a negated word, because the API ignores the minus sign and would find the word; a flag both
    /// asked for and negated; and an operator written with `.raw`, such as `owner:x`, because docs have none: the API
    /// reads it as a title word and finds nothing.
    @SearchFilters(parameters: .archived, .createdByMe, .followedByMe)
    public struct SearchFilter: Sendable, Hashable {}
}

extension Doc.SearchFilter {
    /// Checks what only a doc search needs: some words, and none of them negated.
    ///
    /// - Throws: ``ShortcutError/validation(fields:response:)`` naming each filter that cannot be sent.
    static func requireWords(_ filters: [Self]) throws {
        var violations: [ShortcutError.Field] = []
        var hasWords = false

        for (index, filter) in filters.enumerated() {
            guard case .inline(let query) = filter.term.delivery else {
                continue
            }

            if query.isNegated {
                violations.append(
                    .init(
                        name: "query[\(index)]", reason: "a word cannot be excluded: the API ignores the minus sign"))
            } else {
                hasWords = true
            }
        }

        if !hasWords && violations.isEmpty {
            violations.append(.init(name: "query", reason: "must not be empty"))
        }

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }
    }
}
