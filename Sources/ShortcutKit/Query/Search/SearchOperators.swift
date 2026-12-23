import Foundation

/// A search operator: a name, such as `owner`, with the type of value it takes and how it is written in a query.
///
/// This is the one place an operator is defined. A search accepts it when the search's filter lists it in
/// `@SearchFilters`, which writes the filter's static function from the operator of the same name.
public protocol SearchOperator {
    associatedtype Value: Sendable

    /// The operator this is, such as ``SearchTerm/Operator/skillSet``, which Shortcut writes as `skill-set`.
    static var operatorName: SearchTerm.Operator { get }

    /// The term for a value, with the reason it cannot be sent if there is one.
    static func term(for value: Value) throws -> SearchTerm
}

/// An operator that takes no value, such as `is:blocked`. `@SearchFilters` writes it as a static property.
public protocol SearchFlag {
    /// The term the flag adds to the query.
    static var term: SearchTerm { get }
}

/// The operators `@SearchFilters` can write onto a filter. Each has a type of the same name in ``SearchOperators``.
///
/// The operators are Shortcut's [search operators](https://www.shortcut.com/help/fields-and-features/search-operators),
/// and the few its web app lists that the article does not: `workflow`, `iteration`, `started`, `externalLink` and
/// `externalID`, and the matching `has` values.
///
/// `progress` and `has` name the values the search accepts, because each kind of search accepts different ones, and
/// `state` names where its values come from, because a story and an epic have different states.
public enum SearchOperatorName: Sendable {
    case id
    case storyType
    case estimate
    case team
    case label
    case epic
    case objective
    case workflow
    case iteration
    case owner
    case requester
    case title
    case description
    case comment
    case pullRequest
    case branch
    case commit
    case externalLink
    case externalID
    case skillSet
    case productArea
    case technicalArea
    case priority
    case severity
    case created
    case updated
    case completed
    case moved
    case started
    case due

    /// `state:`, with the source of the states: ``LookupSource/workflowStates`` or ``LookupSource/epicStates``.
    case state(LookupSource)

    /// `is:` with the progress values the search accepts.
    case progress([SearchOperators.Progress])

    /// `has:` with the values the search accepts.
    case has([SearchOperators.Has])
}

/// The operators that take no value. Each has a type of the same name in ``SearchFlags``.
public enum SearchFlagName: Sendable {
    case archived
    case unestimated
    case blocked
    case blocker
    case overdue
}

/// The search operators. See the [Shortcut search
/// operators](https://www.shortcut.com/help/fields-and-features/search-operators) for what each one finds. Which
/// searches accept each is given by that search's filter, such as ``Story/SearchFilter``.
///
/// ## How the API reads a query
///
/// From checking each of these against a live workspace:
///
/// - An operator that a kind of entity does not support is accepted and finds nothing. It is not an error. Objectives
///   support `id`, `title`, `is:archived`, `created`, `updated`, `started` and `completed`, and iterations support
///   `id`, `title`, `team`, `has:team`, `created` and `updated`. An `owner`, `state` or `has:` operator finds no
///   objectives and no iterations. `description:` finds objectives by the words of their description.
/// - A date the API cannot read is dropped from the query: `created:nonsense` and `created:2026-13-01` do not filter,
///   and a query with nothing else in it finds nothing. A day that reads but does not exist, such as `2026-02-31`,
///   finds nothing. The filter throws for both when it is made, so nothing is sent.
/// - A day is read in a time zone west of UTC, not in UTC, and the API does not say which. An epic with a deadline of
///   `2026-08-01T00:00:00Z` is found by `due:2026-07-31` and not by `due:2026-08-01`. Both ends of a range are
///   included.
/// - `is:overdue` finds a story or epic whose deadline has passed, whether or not it is done.
/// - Words with no operator match a title, a description and a comment, and do not match a label.
/// - Matching ignores case and works on the start of a word: `title:stor` finds `Story`, and `title:tor` does not.
/// - Repeating an operator combines with AND, and the API has no OR. A leading `-` negates a term.
/// - `limit` must be from 1 to 100.
public enum SearchOperators {}

/// The search operators that take no value, written as `is:` terms.
public enum SearchFlags {}
