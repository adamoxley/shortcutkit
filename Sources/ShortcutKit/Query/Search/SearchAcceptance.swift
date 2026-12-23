/// What a search filter accepts in a raw query, written by `@SearchFilters`: the operators that take a value, and the `is:` and `has:` terms.
public struct SearchAcceptance: Sendable {
    /// The operators written `name:value`, such as `owner`.
    package let names: Set<String>

    /// The whole terms of `is:` and `has:`, such as `is:started` and `has:comment`.
    package let terms: Set<String>

    package init(names: [SearchTerm.Operator], terms: [String]) {
        self.names = Set(names.map(\.name))
        self.terms = Set(terms)
    }

    /// Why a raw query has a term this search does not accept, or `nil` when every term is accepted. Words with no
    /// operator, and a value in quotes, are not looked at.
    package func problem(in query: String) -> String? {
        for token in SearchRawDates.tokens(of: query) {
            let term = token.hasPrefix("-") ? String(token.dropFirst()) : token

            guard let colon = term.firstIndex(of: ":") else {
                continue
            }

            let name = String(term[..<colon])

            guard !name.isEmpty, name.allSatisfy({ $0.isLetter || $0 == "-" }) else {
                continue
            }

            if name == "is" || name == "has" {
                if !terms.contains(term) {
                    return "\(term) is not a filter of this search"
                }
            } else if !names.contains(name) {
                return "\(name): is not an operator of this search"
            }
        }

        return nil
    }
}
