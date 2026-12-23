import Foundation

/// Text for a search operator that matches words or names, such as `title:` or `epic:`.
///
/// Shortcut reads an unquoted value as a word, so a value with a space in it would be split across fields, and a
/// quoted value as a whole. A string literal is a ``containing(_:)`` value, and a name or phrase with a space needs
/// ``exactly(_:)``.
///
/// ```swift
/// .epic("growth")                     // epic:growth, any epic with "growth" in its title
/// .epic(.exactly("growth hacks"))     // epic:"growth hacks"
/// ```
public enum SearchText: Sendable, Hashable, ExpressibleByStringLiteral {
    /// A single word, sent unquoted. A value that is empty or has whitespace or a double quote in it makes the filter
    /// throw ``ShortcutError/validation(fields:response:)`` when it is made.
    case containing(String)

    /// A whole name or phrase, sent in double quotes. A value that is empty or has a double quote in it makes the
    /// filter throw ``ShortcutError/validation(fields:response:)`` when it is made, because the SDK does not
    /// know that a quote inside a quoted value can be escaped.
    case exactly(String)

    public init(stringLiteral value: String) {
        self = .containing(value)
    }

    /// The term for an operator of this name.
    package func term(_ name: SearchTerm.Operator) throws -> SearchTerm {
        switch self {
        case .containing(let value): try SearchTerm(name, .word(value))
        case .exactly(let value): try SearchTerm(name, .phrase(value))
        }
    }
}

/// An operator whose value is ``SearchText``, written as `name:value`.
public protocol SearchTextOperator: SearchOperator where Value == SearchText {
    // `operatorName` is the requirement of `SearchOperator`.
}

extension SearchTextOperator {
    public static func term(for value: SearchText) throws -> SearchTerm {
        try value.term(operatorName)
    }
}

extension SearchOperators {
    /// `title:`: what has a word or phrase in its title. Accepted by stories, epics, iterations and objectives.
    ///
    /// Shortcut documents wrapping a phrase in double quotes: `title:"hello world"`.
    public enum Title: SearchTextOperator { public static let operatorName = SearchTerm.Operator.title }

    /// `description:`: what has a word or phrase in its description. Accepted by stories, epics and objectives.
    public enum Description: SearchTextOperator { public static let operatorName = SearchTerm.Operator.description }

    /// `comment:`: what has a word or phrase in a comment. Accepted by stories and epics.
    public enum Comment: SearchTextOperator { public static let operatorName = SearchTerm.Operator.comment }

    /// `iteration:`: stories in an iteration. Shortcut's web app lists this operator, and its help article does not,
    /// so what it matches is not documented. Accepted by stories.
    public enum Iteration: SearchTextOperator { public static let operatorName = SearchTerm.Operator.iteration }

    /// `external-id:`: stories with an identifier from another system. Shortcut's web app lists this operator, and
    /// its help article does not, so what it matches is not documented. Accepted by stories.
    public enum ExternalID: SearchTextOperator { public static let operatorName = SearchTerm.Operator.externalID }

    /// `skill-set:`: stories with a value of Shortcut's Skill Set custom field. Accepted by stories.
    ///
    /// Shortcut says advanced custom fields cannot be used as search operators.
    public enum SkillSet: SearchTextOperator { public static let operatorName = SearchTerm.Operator.skillSet }

    /// `product-area:`: stories with a value of Shortcut's Product Area custom field. Accepted by stories.
    public enum ProductArea: SearchTextOperator { public static let operatorName = SearchTerm.Operator.productArea }

    /// `technical-area:`: stories with a value of Shortcut's Technical Area custom field. Accepted by stories.
    public enum TechnicalArea: SearchTextOperator { public static let operatorName = SearchTerm.Operator.technicalArea }

    /// `priority:`: stories with a value of Shortcut's Priority custom field. Accepted by stories.
    public enum Priority: SearchTextOperator { public static let operatorName = SearchTerm.Operator.priority }

    /// `severity:`: stories with a value of Shortcut's Severity custom field. Accepted by stories.
    public enum Severity: SearchTextOperator { public static let operatorName = SearchTerm.Operator.severity }
}
