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
    /// A single word, sent unquoted. A value that is empty or has whitespace or a double quote in it makes the search
    /// throw ``ShortcutError/validation(fields:response:)`` before anything is sent.
    case containing(String)

    /// A whole name or phrase, sent in double quotes. A value that is empty or has a double quote in it makes the
    /// search throw ``ShortcutError/validation(fields:response:)`` before anything is sent, because the SDK does not
    /// know that a quote inside a quoted value can be escaped.
    case exactly(String)

    public init(stringLiteral value: String) {
        self = .containing(value)
    }

    /// The term for an operator of this name.
    package func term(_ name: String) -> SearchTerm {
        switch self {
        case .containing(let value):
            let isInvalid = value.isEmpty || value.contains(where: \.isWhitespace) || value.contains("\"")

            return SearchTerm(
                "\(name):\(value)",
                operatorName: name,
                problem: isInvalid
                    ? "a value must not be empty or contain whitespace or a double quote, use `.exactly` for a phrase"
                    : nil)

        case .exactly(let value):
            let quoted = SearchTerm.quoted(value)
            let isBlank = value.allSatisfy(\.isWhitespace)

            return SearchTerm(
                "\(name):\(quoted.text)", operatorName: name,
                problem: isBlank ? "a value must not be empty" : quoted.problem)
        }
    }
}

/// An operator whose value is ``SearchText``, written as `name:value`.
public protocol SearchTextOperator: SearchOperator where Value == SearchText {
    /// The operator as Shortcut writes it, such as `skill-set`.
    static var operatorName: String { get }
}

extension SearchTextOperator {
    public static func term(for value: SearchText) -> SearchTerm {
        value.term(operatorName)
    }
}

extension SearchOperators {
    /// `title:`: what has a word or phrase in its title. Accepted by stories, epics, iterations and objectives.
    ///
    /// Shortcut documents wrapping a phrase in double quotes: `title:"hello world"`.
    public enum Title: SearchTextOperator { public static let operatorName = "title" }

    /// `description:`: what has a word or phrase in its description. Accepted by stories, epics and objectives.
    public enum Description: SearchTextOperator { public static let operatorName = "description" }

    /// `comment:`: what has a word or phrase in a comment. Accepted by stories and epics.
    public enum Comment: SearchTextOperator { public static let operatorName = "comment" }

    /// `state:`: stories in a workflow state, such as `state:"ready for dev"`. Accepted by stories and epics, which match the state's name.
    public enum State: SearchTextOperator { public static let operatorName = "state" }

    /// `epic:`: stories in epics with a word in the title, or an exact title with ``SearchText/exactly(_:)``. Accepted
    /// by stories.
    public enum Epic: SearchTextOperator { public static let operatorName = "epic" }

    /// `objective:`: stories in the epics of an objective, named in double quotes when it has several words. Accepted
    /// by stories.
    public enum Objective: SearchTextOperator { public static let operatorName = "objective" }

    /// `team:`: what is associated with a team, by the team's display name and not its mention name. Accepted by
    /// stories, epics and iterations.
    public enum Team: SearchTextOperator { public static let operatorName = "team" }

    /// `label:`: what has a label, in double quotes when it has several words. Accepted by stories and epics.
    ///
    /// A story in an epic does not inherit the epic's labels.
    public enum Label: SearchTextOperator { public static let operatorName = "label" }

    /// `workflow:`: stories in a workflow. Shortcut's web app lists this operator, and its help article does not, so
    /// what it matches is not documented. Accepted by stories.
    public enum Workflow: SearchTextOperator { public static let operatorName = "workflow" }

    /// `iteration:`: stories in an iteration. Shortcut's web app lists this operator, and its help article does not,
    /// so what it matches is not documented. Accepted by stories.
    public enum Iteration: SearchTextOperator { public static let operatorName = "iteration" }

    /// `external-id:`: stories with an identifier from another system. Shortcut's web app lists this operator, and
    /// its help article does not, so what it matches is not documented. Accepted by stories.
    public enum ExternalID: SearchTextOperator { public static let operatorName = "external-id" }

    /// `skill-set:`: stories with a value of Shortcut's Skill Set custom field. Accepted by stories.
    ///
    /// Shortcut says advanced custom fields cannot be used as search operators.
    public enum SkillSet: SearchTextOperator { public static let operatorName = "skill-set" }

    /// `product-area:`: stories with a value of Shortcut's Product Area custom field. Accepted by stories.
    public enum ProductArea: SearchTextOperator { public static let operatorName = "product-area" }

    /// `technical-area:`: stories with a value of Shortcut's Technical Area custom field. Accepted by stories.
    public enum TechnicalArea: SearchTextOperator { public static let operatorName = "technical-area" }

    /// `priority:`: stories with a value of Shortcut's Priority custom field. Accepted by stories.
    public enum Priority: SearchTextOperator { public static let operatorName = "priority" }

    /// `severity:`: stories with a value of Shortcut's Severity custom field. Accepted by stories.
    public enum Severity: SearchTextOperator { public static let operatorName = "severity" }
}
