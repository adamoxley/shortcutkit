import Foundation

/// A filter of one kind of search, such as ``Story/SearchFilter``. The `@SearchFilters` macro writes each one.
///
/// Every search filter has the three below, whatever it is searching. The operators that only some searches accept,
/// such as `owner`, are written onto the filters of the searches that accept them, so a search cannot be given an
/// operator it does not support.
public protocol SearchFiltering: Sendable, Hashable {
    var term: SearchTerm { get }

    /// What the filter accepts in a raw query.
    static var accepted: SearchAcceptance { get }

    init(_ term: SearchTerm)
}

extension SearchFiltering {
    /// Stories, epics or whatever is searched that match words in their title, description or comments.
    ///
    /// The words are sent as one quoted phrase. A phrase that is empty or has a double quote in it makes the search
    /// throw ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public static func text(_ words: String) -> Self {
        let quoted = SearchTerm.quoted(words)
        let isBlank = words.allSatisfy(\.isWhitespace)

        return Self(
            SearchTerm(quoted.text, problem: isBlank ? "free text must not be empty" : quoted.problem))
    }

    /// Stories, epics or whatever is searched that match every one of the words, in any order, in their title, description
    /// or comments.
    ///
    /// The words are sent unquoted, so `.words("Live Island")` finds "Live Activities and Dynamic Island", which
    /// ``text(_:)`` does not. A double quote in the text is replaced by a space, so typed input cannot make the search
    /// throw. Text with no word left in it makes the search throw ``ShortcutError/validation(fields:response:)``
    /// before anything is sent.
    ///
    /// ``not(_:)`` excludes each word on its own: `.not(.words("draft wip"))` is `-draft -wip`.
    public static func words(_ text: String) -> Self {
        let words = text.replacingOccurrences(of: "\"", with: " ").split(whereSeparator: \.isWhitespace)

        return Self(
            SearchTerm(
                words.joined(separator: " "), problem: words.isEmpty ? "free text must not be empty" : nil,
                isWordList: true))
    }

    /// Matches what the filter does not: `.not(.owner(adam))` is `-owner:adam`.
    ///
    /// Negating a negated filter gives the original back. The API's documentation says any operator can be negated, but
    /// the SDK has not checked each one.
    public static func not(_ filter: Self) -> Self {
        Self(filter.term.negated())
    }

    /// A query term the SDK does not model, added to the query as written, such as `label:"in review"`.
    ///
    /// The SDK does not model the text, so it cannot say what it does: Shortcut's
    /// [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) are the reference. It
    /// does check that every operator is one this search has, so `.raw("owner:adam")` on an objective search throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent, because the API would find nothing. An
    /// empty one throws too, and so does a `created`, `updated`, `completed`, `moved`, `started` or `due` value that is not a day that exists, a
    /// range, `today`, `yesterday`, or `tomorrow` for `due`, because the API ignores a date it cannot read and
    /// returns everything.
    public static func raw(_ query: String) -> Self {
        guard !query.allSatisfy(\.isWhitespace) else {
            return Self(SearchTerm(query, problem: "a raw filter must not be empty"))
        }

        return Self(
            SearchTerm(query, problem: accepted.problem(in: query) ?? SearchRawDates.problem(in: query)))
    }
}

/// Renders the filters of a search, and checks them.
package enum SearchQuery {
    /// The `query` the API receives: the filters' terms joined by a space.
    ///
    /// - Throws: ``ShortcutError/validation(fields:response:)`` for a search with no filters, or naming each filter
    ///   that cannot be sent.
    package static func render<Filter: SearchFiltering>(_ filters: [Filter]) throws -> String {
        guard !filters.isEmpty else {
            throw ShortcutError.validation(
                fields: [.init(name: "query", reason: "a search needs at least one filter")], response: nil)
        }

        let problems = filters.enumerated().compactMap { index, filter in
            filter.term.problem.map { ShortcutError.Field(name: "query[\(index)]", reason: $0) }
        }

        let types = filters.filter { $0.term.operatorName == "type" && !$0.term.isNegated }.count

        let contradictions = SearchTerm.Parameter.allCases.filter { parameter in
            Set(parameterValues(of: filters).filter { $0.parameter == parameter }.map(\.isOn)).count > 1
        }.map { ShortcutError.Field(name: $0.name, reason: "is both asked for and excluded") }

        guard problems.isEmpty, types <= 1, contradictions.isEmpty else {
            let only =
                types > 1
                ? [ShortcutError.Field(name: "query", reason: "only one type filter is allowed")] : []

            throw ShortcutError.validation(fields: problems + only + contradictions, response: nil)
        }

        return filters.compactMap(\.term.queryText).joined(separator: " ")
    }

    /// The request parameters the filters ask for, one for each parameter named. A parameter named twice with one value
    /// is sent once. ``render(_:)`` rejects one named with two.
    package static func parameters<Filter: SearchFiltering>(_ filters: [Filter]) -> [URLQueryItem] {
        var seen = Set<SearchTerm.Parameter>()

        return parameterValues(of: filters).compactMap { value in
            seen.insert(value.parameter).inserted
                ? URLQueryItem(name: value.parameter.name, value: value.isOn ? "true" : "false") : nil
        }
    }

    private static func parameterValues<Filter: SearchFiltering>(
        of filters: [Filter]
    ) -> [(parameter: SearchTerm.Parameter, isOn: Bool)] {
        filters.compactMap { filter in
            guard case .parameter(let parameter, let isOn) = filter.term.delivery else {
                return nil
            }

            return (parameter, isOn)
        }
    }
}

extension PageRequest {
    /// The request for the first page of a search: the filters' `query`, the `limit` if there is one, and `fields`.
    ///
    /// - Parameters:
    ///   - path: The path of the search, such as `/stories/search`.
    ///   - filters: What to find. See ``SearchQuery/render(_:)`` for what is rejected.
    ///   - limit: How many items a page holds, from 1 to 100.
    ///   - fields: The `fields` query item of the selection.
    package static func search<Filter: SearchFiltering>(
        path: String,
        filters: [Filter],
        limit: Int?,
        fields: URLQueryItem?
    ) throws -> PageRequest {
        var parameters = [URLQueryItem(name: "query", value: try SearchQuery.render(filters))]
        parameters += SearchQuery.parameters(filters)

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        return PageRequest(path: path, parameters: parameters, fields: fields)
    }
}
