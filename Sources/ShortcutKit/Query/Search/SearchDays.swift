import Foundation

/// A day, or a range of days, for a date operator such as `created:` or `updated:`.
///
/// A day has no time zone. The API reads one, west of UTC and not UTC itself, and does not say which: a deadline stored
/// as `2026-08-01T00:00:00Z` matches `due:2026-07-31`, so compare days with the values the API returns before relying
/// on an edge. A range includes both of its ends, and a range can run from a day to `today` or `yesterday`, or the
/// other way.
public enum SearchDays: Sendable, Hashable {
    /// One day: `created:2026-01-05`.
    case day(CalendarDay)

    /// From one day to another: `2026-01-05..2026-02-01`. A start after the end makes the filter throw
    /// ``ShortcutError/validation(fields:response:)`` when it is made, as does a day that does not exist.
    case between(CalendarDay, CalendarDay)

    /// From one day to `today` or `yesterday`: `2026-01-05..today`.
    case dayToRelative(CalendarDay, Relative)

    /// From `today` or `yesterday` to one day: `yesterday..2026-02-01`.
    case relativeToDay(Relative, CalendarDay)

    /// From a day onwards, with no end: `2026-01-05..*`.
    case from(CalendarDay)

    /// Up to a day, with no start: `*..2026-02-01`.
    case through(CalendarDay)

    /// `today`.
    case today

    /// `yesterday`.
    case yesterday

    /// A day the API names relative to now.
    public enum Relative: String, Sendable, Hashable {
        case today
        case yesterday
    }

    package var text: String {
        switch self {
        case .day(let day): "\(day)"
        case .between(let start, let end): "\(start)..\(end)"
        case .dayToRelative(let start, let end): "\(start)..\(end.rawValue)"
        case .relativeToDay(let start, let end): "\(start.rawValue)..\(end)"
        case .from(let start): "\(start)..*"
        case .through(let end): "*..\(end)"
        case .today: "today"
        case .yesterday: "yesterday"
        }
    }

    package var problem: String? {
        let days: [CalendarDay] =
            switch self {
            case .day(let day), .from(let day), .through(let day): [day]
            case .dayToRelative(let day, _), .relativeToDay(_, let day): [day]
            case .between(let start, let end): [start, end]
            case .today, .yesterday: []
            }

        if let missing = days.first(where: { !$0.exists }) {
            return "\(missing) is not a day on the calendar"
        }

        if case .between(let start, let end) = self, start > end {
            return "the start day must not be after the end day"
        }

        return nil
    }
}

/// A day, or a range of days, for the `due:` operator. It is ``SearchDays`` with `tomorrow`, which Shortcut accepts
/// for `due:` only.
public enum SearchDueDays: Sendable, Hashable {
    /// One day: `due:2026-01-05`.
    case day(CalendarDay)

    /// From one day to another. A start after the end makes the filter throw
    /// ``ShortcutError/validation(fields:response:)`` when it is made.
    case between(CalendarDay, CalendarDay)

    /// From one day to `today`, `yesterday` or `tomorrow`: `2026-01-05..tomorrow`.
    case dayToRelative(CalendarDay, Relative)

    /// From `today`, `yesterday` or `tomorrow` to one day.
    case relativeToDay(Relative, CalendarDay)

    /// From a day onwards, with no end.
    case from(CalendarDay)

    /// Up to a day, with no start.
    case through(CalendarDay)

    /// `today`.
    case today

    /// `yesterday`.
    case yesterday

    /// `tomorrow`. Shortcut accepts it for `due:` only.
    case tomorrow

    /// A day the API names relative to now. `tomorrow` is accepted for `due:` only.
    public enum Relative: String, Sendable, Hashable {
        case today
        case yesterday
        case tomorrow
    }

    package var text: String {
        switch self {
        case .day(let day): "\(day)"
        case .between(let start, let end): "\(start)..\(end)"
        case .dayToRelative(let start, let end): "\(start)..\(end.rawValue)"
        case .relativeToDay(let start, let end): "\(start.rawValue)..\(end)"
        case .from(let start): "\(start)..*"
        case .through(let end): "*..\(end)"
        case .today: "today"
        case .yesterday: "yesterday"
        case .tomorrow: "tomorrow"
        }
    }

    package var problem: String? {
        switch self {
        case .day(let day): SearchDays.day(day).problem
        case .between(let start, let end): SearchDays.between(start, end).problem
        case .dayToRelative(let day, _), .relativeToDay(_, let day), .from(let day):
            SearchDays.from(day).problem
        case .through(let day): SearchDays.through(day).problem
        case .today, .yesterday, .tomorrow: nil
        }
    }
}

/// An operator whose value is ``SearchDays``, written as `name:days`.
public protocol SearchDaysOperator: SearchOperator where Value == SearchDays {
    // `operatorName` is the requirement of `SearchOperator`.
}

extension SearchDaysOperator {
    public static func term(for days: SearchDays) throws -> SearchTerm {
        try SearchTerm(operatorName, .days(days))
    }
}

extension SearchOperators {
    /// `created:`: what was created on, before or after a day. Accepted by stories, epics, iterations and objectives.
    public enum Created: SearchDaysOperator { public static let operatorName = SearchTerm.Operator.created }

    /// `updated:`: what last changed on a day or within a range. Accepted by stories, epics, iterations and objectives.
    public enum Updated: SearchDaysOperator { public static let operatorName = SearchTerm.Operator.updated }

    /// `completed:`: what was completed on a day or within a range, such as `completed:2026-01-01..*`. Accepted by
    /// stories, epics and objectives.
    public enum Completed: SearchDaysOperator { public static let operatorName = SearchTerm.Operator.completed }

    /// `moved:`: stories that changed workflow state on a day or within a range. Accepted by stories.
    public enum Moved: SearchDaysOperator { public static let operatorName = SearchTerm.Operator.moved }

    /// `started:`: what was started on a day or within a range. Shortcut's web app lists this operator, and its help
    /// article does not, so what it matches is not documented. Accepted by stories, epics and objectives.
    public enum Started: SearchDaysOperator { public static let operatorName = SearchTerm.Operator.started }

    /// `due:`: what has a due date on a day or within a range. It also accepts `tomorrow`. Accepted by stories and
    /// epics.
    public enum Due: SearchOperator {
        public typealias Value = SearchDueDays
        public static let operatorName = SearchTerm.Operator.due

        public static func term(for days: SearchDueDays) throws -> SearchTerm {
            try SearchTerm(.due, .dueDays(days))
        }
    }
}
