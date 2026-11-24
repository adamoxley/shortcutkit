import Foundation

/// A day, or a range of days, for a date operator such as `created:` or `updated:`.
///
/// A day has no time zone, and this SDK has not checked how the API reads one: in UTC or in the workspace's time zone,
/// whether range bounds are inclusive, or whether an open end works. Shortcut does not allow a numeric day and a
/// relative one in the same range, such as `2024-01-01..today`, and a case here cannot mix them.
public enum SearchDays: Sendable, Hashable {
    /// One day: `created:2026-01-05`.
    case day(CalendarDay)

    /// From one day to another: `2026-01-05..2026-02-01`. A start after the end makes the search throw
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent, as does a day that does not exist.
    case between(CalendarDay, CalendarDay)

    /// From a day onwards, with no end: `2026-01-05..*`.
    case from(CalendarDay)

    /// Up to a day, with no start: `*..2026-02-01`.
    case through(CalendarDay)

    /// `today`.
    case today

    /// `yesterday`.
    case yesterday

    package var text: String {
        switch self {
        case .day(let day): "\(day)"
        case .between(let start, let end): "\(start)..\(end)"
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

    /// From one day to another. A start after the end makes the search throw
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent.
    case between(CalendarDay, CalendarDay)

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

    package var days: SearchDays? {
        switch self {
        case .day(let day): .day(day)
        case .between(let start, let end): .between(start, end)
        case .from(let start): .from(start)
        case .through(let end): .through(end)
        case .today: .today
        case .yesterday: .yesterday
        case .tomorrow: nil
        }
    }
}

/// An operator whose value is ``SearchDays``, written as `name:days`.
public protocol SearchDaysOperator: SearchOperator where Value == SearchDays {
    /// The operator as Shortcut writes it.
    static var operatorName: String { get }
}

extension SearchDaysOperator {
    public static func term(for days: SearchDays) -> SearchTerm {
        SearchTerm("\(operatorName):\(days.text)", operatorName: operatorName, problem: days.problem)
    }
}

extension SearchOperators {
    /// `created:`: what was created on, before or after a day. Accepted by stories.
    public enum Created: SearchDaysOperator { public static let operatorName = "created" }

    /// `updated:`: what last changed on a day or within a range. Accepted by stories and epics.
    public enum Updated: SearchDaysOperator { public static let operatorName = "updated" }

    /// `completed:`: stories completed on a day or within a range, such as `completed:2026-01-01..*`. Accepted by
    /// stories.
    public enum Completed: SearchDaysOperator { public static let operatorName = "completed" }

    /// `moved:`: stories that changed workflow state on a day or within a range. Accepted by stories.
    public enum Moved: SearchDaysOperator { public static let operatorName = "moved" }

    /// `started:`: stories started on a day or within a range. Shortcut's web app lists this operator, and its help
    /// article does not, so what it matches is not documented. Accepted by stories.
    public enum Started: SearchDaysOperator { public static let operatorName = "started" }

    /// `due:`: stories with a due date on a day or within a range. It also accepts `tomorrow`. Accepted by stories.
    public enum Due: SearchOperator {
        public typealias Value = SearchDueDays

        public static func term(for days: SearchDueDays) -> SearchTerm {
            guard let shared = days.days else {
                return SearchTerm("due:tomorrow", operatorName: "due")
            }

            return SearchTerm("due:\(shared.text)", operatorName: "due", problem: shared.problem)
        }
    }
}
