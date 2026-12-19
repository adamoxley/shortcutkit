/// One piece of a search query, as a filter renders it. You never build one: use the filters of the resource you are
/// searching, such as ``Story/SearchFilter``.
///
/// A term is sent in one of two ways, its ``Delivery``: written into the `query` text, as `is:archived` is, or as a
/// parameter of the request of its own, as `created_by_me=true` is. A filter does not say which: the search sends it.
public struct SearchTerm: Sendable, Hashable {
    /// How the API reads a term.
    package enum Delivery: Sendable, Hashable {
        /// Written into the `query` text, such as `is:archived`. A leading `-` negates it.
        case inline(Inline)

        /// A parameter of the request, such as `archived=true`. `false` negates it.
        case parameter(Parameter, isOn: Bool)
    }

    /// The text of a term that is sent in the query.
    package struct Inline: Sendable, Hashable {
        /// The operator and its value, as written in the query: `owner:adam`.
        package let text: String

        /// The operator's name, such as `owner`, or `nil` for a term that is not one operator, such as free text.
        package let operatorName: String?

        /// Whether the term is negated with a leading `-`.
        package let isNegated: Bool

        /// Whether the term is a list of bare words, which negate one by one: `-draft -wip`.
        package let isWordList: Bool
    }

    /// The filters the API takes as parameters of the request and not as terms of the query.
    public enum Parameter: Sendable, Hashable, CaseIterable {
        case archived
        case createdByMe
        case followedByMe

        /// The parameter as the API names it.
        public var name: String {
            switch self {
            case .archived: "archived"
            case .createdByMe: "created_by_me"
            case .followedByMe: "followed_by_me"
            }
        }
    }

    package let delivery: Delivery

    /// Why the term cannot be sent, or `nil` when it can. A search reports it as ``ShortcutError/validation(fields:response:)``
    /// before anything is sent.
    package let problem: String?

    package init(_ delivery: Delivery, problem: String? = nil) {
        self.delivery = delivery
        self.problem = problem
    }

    /// A term written into the query.
    package init(
        _ text: String, operatorName: String? = nil, problem: String? = nil, isNegated: Bool = false,
        isWordList: Bool = false
    ) {
        self.init(
            .inline(Inline(text: text, operatorName: operatorName, isNegated: isNegated, isWordList: isWordList)),
            problem: problem)
    }

    /// A term sent as a parameter of the request.
    package init(_ parameter: Parameter, isOn: Bool = true) {
        self.init(.parameter(parameter, isOn: isOn))
    }

    /// The text of the term: what is written in the query, or the name of the parameter.
    package var text: String {
        switch delivery {
        case .inline(let inline): inline.text
        case .parameter(let parameter, _): parameter.name
        }
    }

    /// The operator's name, such as `owner`, or `nil` for a term that is not one operator, and for a parameter.
    package var operatorName: String? {
        guard case .inline(let inline) = delivery else {
            return nil
        }

        return inline.operatorName
    }

    /// Whether the term excludes what it names: a leading `-` in the query, or a parameter sent as `false`.
    package var isNegated: Bool {
        switch delivery {
        case .inline(let inline): inline.isNegated
        case .parameter(_, let isOn): !isOn
        }
    }

    /// The term as it joins the query, or `nil` for a term that is sent as a parameter.
    package var queryText: String? {
        guard case .inline(let inline) = delivery else {
            return nil
        }

        guard inline.isNegated else {
            return inline.text
        }

        guard inline.isWordList else {
            return "-\(inline.text)"
        }

        return inline.text.split(separator: " ").map { "-\($0)" }.joined(separator: " ")
    }

    /// The term with its negation flipped, so negating a negated term gives the original back.
    package func negated() -> Self {
        switch delivery {
        case .inline(let inline):
            Self(
                .inline(
                    Inline(
                        text: inline.text, operatorName: inline.operatorName, isNegated: !inline.isNegated,
                        isWordList: inline.isWordList)),
                problem: problem)
        case .parameter(let parameter, let isOn):
            Self(.parameter(parameter, isOn: !isOn), problem: problem)
        }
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
