import Foundation

/// A search operator: a name, such as `owner`, with the type of value it takes and how it is written in a query.
///
/// This is the one place an operator is defined. A search accepts it when the search's filter lists it in
/// `@SearchFilters`, which writes the filter's static function from the operator of the same name.
public protocol SearchOperator {
    associatedtype Value: Sendable & Hashable

    /// The term for a value, with the reason it cannot be sent if there is one.
    static func term(for value: Value) -> SearchTerm
}

/// The operators `@SearchFilters` can write onto a filter. Each has a type of the same name in ``SearchOperators``.
public enum SearchOperatorName: Sendable {
    case owner
    case progress
    case completed
}

/// The search operators. See the [Shortcut search operators](https://www.shortcut.com/help/fields-and-features/search-operators)
/// for what each one finds. Which searches accept each is given by that search's filter, such as ``Story/SearchFilter``.
public enum SearchOperators {
    /// `owner:<mention name>`: what is owned by a member. The value is the member's mention name, without the `@`.
    ///
    /// A name that is empty or has whitespace in it makes the search throw ``ShortcutError/validation(fields:response:)``
    /// before anything is sent.
    public enum Owner: SearchOperator {
        public typealias Value = String

        public static func term(for mention: String) -> SearchTerm {
            let isInvalid = mention.isEmpty || mention.contains(where: \.isWhitespace)

            return SearchTerm(
                "owner:\(mention)",
                problem: isInvalid ? "an owner's mention name must not be empty or contain whitespace" : nil)
        }
    }

    /// `is:started`, `is:unstarted` or `is:done`: what is in any workflow state of that category.
    public enum Progress: String, SearchOperator, Sendable, Hashable {
        case started
        case unstarted
        case done

        public typealias Value = Self

        public static func term(for value: Self) -> SearchTerm {
            SearchTerm("is:\(value.rawValue)")
        }
    }

    /// `completed:<days>`: what was completed in a range of days, such as `completed:2026-01-01..*`.
    ///
    /// The day has no time zone, and this SDK has not checked how the API reads it: in UTC or in the workspace's time
    /// zone, whether the bounds are inclusive, or whether an open end works.
    public enum Completed: SearchOperator {
        public typealias Value = CalendarDayRange

        public static func term(for range: CalendarDayRange) -> SearchTerm {
            SearchTerm("completed:\(range.text)")
        }
    }
}
