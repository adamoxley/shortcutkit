import Foundation

/// One piece of a search query, as a filter renders it. You never build one: use the filters of the resource you are
/// searching, such as ``Story/SearchFilter``.
public struct SearchTerm: Sendable, Hashable {
    /// The operator and its value, as written in the query: `owner:adam`.
    package let text: String

    /// The operator's name, such as `owner`, or `nil` for a term that is not one operator, such as free text.
    package let operatorName: String?

    /// Whether the term is negated with a leading `-`.
    package let isNegated: Bool

    /// Whether the term is a list of bare words, which negate one by one: `-draft -wip`.
    package let isWordList: Bool

    /// Why the term cannot be sent, or `nil` when it can. A search reports it as ``ShortcutError/validation(fields:response:)``
    /// before anything is sent.
    package let problem: String?

    package init(
        _ text: String, operatorName: String? = nil, problem: String? = nil, isNegated: Bool = false,
        isWordList: Bool = false
    ) {
        self.text = text
        self.operatorName = operatorName
        self.problem = problem
        self.isNegated = isNegated
        self.isWordList = isWordList
    }

    /// The term as it joins the query.
    package var rendered: String {
        guard isNegated else {
            return text
        }

        guard isWordList else {
            return "-\(text)"
        }

        return text.split(separator: " ").map { "-\($0)" }.joined(separator: " ")
    }

    /// The term with its negation flipped, so negating a negated term gives the original back.
    package func negated() -> Self {
        Self(text, operatorName: operatorName, problem: problem, isNegated: !isNegated, isWordList: isWordList)
    }

    /// A value quoted for the query, or the reason it cannot be: a double quote inside a quoted value is not known to
    /// be escapable, so it is rejected and never altered.
    package static func quoted(_ value: String) -> (text: String, problem: String?) {
        guard !value.contains("\"") else {
            return ("\"\"", "must not contain a double quote")
        }

        return ("\"\(value)\"", nil)
    }
}
