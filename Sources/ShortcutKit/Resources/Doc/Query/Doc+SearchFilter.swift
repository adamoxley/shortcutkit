extension Doc {
    /// One condition of a doc search. Pass them to ``Docs/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.docs.search(.words("runbook"), .archived, .not(.createdByMe))
    /// ```
    ///
    /// A doc search finds docs by the words of their title, and narrows by three flags: `archived`, `createdByMe` and
    /// `followedByMe`. The API takes the flags as parameters of the request and not as terms of the query, so the SDK
    /// sends them that way, and `.not(.archived)` is sent as `archived=false`. The words are `.text` and `.words`, which
    /// every search filter has. Every word must be in the title, in any order.
    ///
    /// Three things throw ``ShortcutError/validation(fields:response:)`` before anything is sent: no words, because the
    /// API requires some; a negated word, because the API ignores the minus sign and would find the word; and a flag
    /// both asked for and negated. An operator written with `.raw`, such as `owner:x`, throws too, because docs have
    /// none: the API reads it as a title word and finds nothing.
    @SearchFilters(flags: .archived, .createdByMe, .followedByMe)
    public struct SearchFilter: Sendable, Hashable {}
}

extension Doc.SearchFilter {
    /// What a list of filters sends: the query, and the three parameters.
    struct Parameters {
        var query: String
        var archived: Bool?
        var createdByMe: Bool?
        var followedByMe: Bool?
    }

    private enum Flag: CaseIterable {
        case archived
        case createdByMe
        case followedByMe

        var term: SearchTerm {
            switch self {
            case .archived: SearchFlags.Archived.term
            case .createdByMe: SearchFlags.CreatedByMe.term
            case .followedByMe: SearchFlags.FollowedByMe.term
            }
        }

        var parameter: String {
            switch self {
            case .archived: "archived"
            case .createdByMe: "created_by_me"
            case .followedByMe: "followed_by_me"
            }
        }
    }

    /// The query and parameters of a list of filters.
    ///
    /// - Throws: ``ShortcutError/validation(fields:response:)`` naming each filter that cannot be sent.
    static func parameters(of filters: [Self]) throws -> Parameters {
        var violations: [ShortcutError.Field] = []
        var words: [String] = []
        var flags: [Flag: Bool] = [:]

        for (index, filter) in filters.enumerated() {
            let name = "query[\(index)]"
            let term = filter.term

            if let problem = term.problem {
                violations.append(.init(name: name, reason: problem))
                continue
            }

            let hasDash = term.text.hasPrefix("-")
            let bare = hasDash ? String(term.text.dropFirst()) : term.text
            let isNegated = term.isNegated != hasDash

            if let flag = Flag.allCases.first(where: { $0.term.text == bare }) {
                if let earlier = flags[flag], earlier == isNegated {
                    violations.append(.init(name: flag.parameter, reason: "is both asked for and excluded"))
                }

                flags[flag] = !isNegated
            } else if isNegated {
                violations.append(
                    .init(name: name, reason: "a word cannot be excluded: the API ignores the minus sign"))
            } else {
                words.append(term.text)
            }
        }

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return Parameters(
            query: words.joined(separator: " "), archived: flags[.archived], createdByMe: flags[.createdByMe],
            followedByMe: flags[.followedByMe])
    }
}
