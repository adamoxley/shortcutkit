/// One piece of a search query, as a filter renders it. You never build one: use the filters of the resource you are
/// searching, such as ``Story/SearchFilter``.
///
/// A term is sent in one of two ways, its ``Delivery``: written into the `query` text, as `is:archived` is, or as a
/// parameter of the request of its own, as `created_by_me=true` is. A filter does not say which: the search sends it.
public struct SearchTerm: Sendable, Hashable {
    /// How the API reads a term.
    package enum Delivery: Sendable, Hashable {
        /// Written into the `query` text, such as `is:archived`. A leading `-` negates it.
        case inline(QueryText)

        /// A parameter of the request, such as `archived=true`. `false` negates it.
        case parameter(Parameter, isOn: Bool)
    }

    /// The search operators a term can be written with.
    public enum Operator: Sendable, Hashable, CaseIterable {
        case id, team, objective, label, state, epic, workflow, type, estimate, progress, has
        case pullRequest, branch, commit, externalLink, externalID
        case owner, requester
        case title, description, comment, iteration
        case skillSet, productArea, technicalArea, priority, severity
        case created, updated, completed, moved, started, due

        /// The operator as Shortcut writes it in a query, such as `skill-set`.
        package var name: String {
            switch self {
            case .progress: "is"
            case .pullRequest: "pr"
            case .externalLink: "external-link"
            case .externalID: "external-id"
            case .skillSet: "skill-set"
            case .productArea: "product-area"
            case .technicalArea: "technical-area"
            default: "\(self)"
            }
        }
    }

    /// What follows an operator in a query, or stands alone as words.
    package enum Value: Sendable, Hashable {
        /// One word, sent as it is.
        case word(String)

        /// A name or phrase, sent in double quotes.
        case phrase(String)

        /// Bare words, which negate one by one: `-draft -wip`.
        case words(String)

        /// A day, a range of days, or `today` and `yesterday`.
        case days(SearchDays)

        /// A due day, a range of days, or `today`, `yesterday` and `tomorrow`.
        case dueDays(SearchDueDays)

        /// A query written by hand.
        case raw(String)

        /// What the field is called in the error for a free-text value, which has no operator.
        package var freeTextName: String {
            if case .words = self { "words" } else { "text" }
        }

        /// The value as it is written in the query.
        package var text: String {
            switch self {
            case .word(let text), .words(let text), .raw(let text): text
            case .phrase(let text): "\"\(text)\""
            case .days(let days): days.text
            case .dueDays(let days): days.text
            }
        }

        /// Throws ``ShortcutError/validation(fields:response:)``, naming `field`, when the value cannot be sent. A
        /// double quote inside a quoted value is not known to be escapable, so it is rejected and never altered.
        package func validate(as field: String) throws {
            switch self {
            case .word(let text):
                guard !text.isEmpty else { throw Self.rejected(field, "must not be empty") }
                guard !text.contains(where: \.isWhitespace) else {
                    throw Self.rejected(field, "must not contain whitespace")
                }
                guard !text.contains("\"") else { throw Self.rejected(field, "must not contain a double quote") }

            case .phrase(let text):
                guard !text.allSatisfy(\.isWhitespace) else { throw Self.rejected(field, "must not be empty") }
                guard !text.contains("\"") else { throw Self.rejected(field, "must not contain a double quote") }

            case .words(let text):
                guard !text.allSatisfy(\.isWhitespace) else { throw Self.rejected(field, "must not be empty") }

            case .days(let days):
                if let reason = days.problem { throw Self.rejected(field, reason) }

            case .dueDays(let days):
                if let reason = days.problem { throw Self.rejected(field, reason) }

            case .raw:
                break
            }
        }

        private static func rejected(_ field: String, _ reason: String) -> ShortcutError {
            .validation(fields: [.init(name: field, reason: reason)], response: nil)
        }
    }

    /// The text of a term that is sent in the query.
    package struct QueryText: Sendable, Hashable {
        /// The operator the value belongs to, or `nil` for words with no operator.
        package let operatorName: Operator?

        /// What follows the operator, or the words when there is no operator.
        package let value: Value

        /// Whether the term is negated with a leading `-`.
        package let isNegated: Bool

        /// What is written in the query: the operator and its value, such as `owner:adam`, or the words.
        package var text: String {
            operatorName.map { "\($0.name):\(value.text)" } ?? value.text
        }

        /// The text with its negation flipped.
        package func negated() -> Self {
            Self(operatorName: operatorName, value: value, isNegated: !isNegated)
        }
    }

    /// The filters the API takes as parameters of the request and not as terms of the query.
    public enum Parameter: Sendable, Hashable, CaseIterable {
        case archived
        case createdByMe
        case followedByMe

        /// The parameter as the API names it.
        package var name: String {
            switch self {
            case .archived: "archived"
            case .createdByMe: "created_by_me"
            case .followedByMe: "followed_by_me"
            }
        }
    }

    package let delivery: Delivery

    package init(_ delivery: Delivery) {
        self.delivery = delivery
    }

    /// A term written into the query as an operator and its value.
    package init(_ operatorName: Operator, _ value: Value) throws {
        try value.validate(as: operatorName.name)
        self.init(.inline(QueryText(operatorName: operatorName, value: value, isNegated: false)))
    }

    /// Words written into the query with no operator.
    package init(words value: Value) throws {
        try value.validate(as: value.freeTextName)
        self.init(.inline(QueryText(operatorName: nil, value: value, isNegated: false)))
    }

    /// An `is:` flag. The names are fixed, so there is nothing to check.
    package init(is flag: SearchFlagName) {
        let name =
            switch flag {
            case .archived: "archived"
            case .unestimated: "unestimated"
            case .blocked: "blocked"
            case .blocker: "blocker"
            case .overdue: "overdue"
            }

        self.init(.inline(QueryText(operatorName: .progress, value: .word(name), isNegated: false)))
    }

    /// The operator the term is written with, or `nil` for words and for a parameter.
    package var operatorName: Operator? {
        guard case .inline(let query) = delivery else {
            return nil
        }

        return query.operatorName
    }

    /// A term sent as a parameter of the request.
    package init(_ parameter: Parameter, isOn: Bool = true) {
        self.init(.parameter(parameter, isOn: isOn))
    }

    /// The text of the term: what is written in the query, or the name of the parameter.
    package var text: String {
        switch delivery {
        case .inline(let query): query.text
        case .parameter(let parameter, _): parameter.name
        }
    }

    /// Whether the term excludes what it names: a leading `-` in the query, or a parameter sent as `false`.
    package var isNegated: Bool {
        switch delivery {
        case .inline(let query): query.isNegated
        case .parameter(_, let isOn): !isOn
        }
    }

    /// The term as it joins the query, or `nil` for a term that is sent as a parameter.
    package var queryText: String? {
        guard case .inline(let query) = delivery else {
            return nil
        }

        guard query.isNegated else {
            return query.text
        }

        guard case .words = query.value else {
            return "-\(query.text)"
        }

        return query.text.split(separator: " ").map { "-\($0)" }.joined(separator: " ")
    }

    /// The term with its negation flipped, so negating a negated term gives the original back.
    package func negated() -> Self {
        switch delivery {
        case .inline(let query):
            Self(.inline(query.negated()))
        case .parameter(let parameter, let isOn):
            Self(.parameter(parameter, isOn: !isOn))
        }
    }
}
