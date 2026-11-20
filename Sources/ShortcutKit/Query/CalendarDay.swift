import Foundation

/// A calendar day: a year, a month and a day, with no time and no time zone.
///
/// Shortcut's search operators take days written as `yyyy-MM-dd`, with nothing that says which time zone the day is
/// in. A day is therefore not an instant, and the SDK never converts one into the other behind your back. To get the
/// day an instant falls on, say which calendar and time zone to read it in with ``init(_:in:)``.
public struct CalendarDay: Sendable, Hashable, Comparable, CustomStringConvertible, Encodable {
    public let year: Int
    public let month: Int
    public let day: Int

    /// A day from its parts. The parts are not checked against the calendar.
    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// The day an instant falls on in a calendar.
    ///
    /// The same instant can be on two different days in two time zones, so the calendar, and the time zone it holds,
    /// is not optional.
    ///
    /// ```swift
    /// var calendar = Calendar(identifier: .gregorian)
    /// calendar.timeZone = TimeZone(identifier: "Europe/London")!
    /// let today = CalendarDay(.now, in: calendar)
    /// ```
    public init(_ instant: Date, in calendar: Calendar) {
        let parts = calendar.dateComponents([.year, .month, .day], from: instant)

        self.init(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
    }

    /// The day as `yyyy-MM-dd`.
    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// Encodes the day as `yyyy-MM-dd`.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}

/// A span of calendar days, which may be open at either end.
public enum CalendarDayRange: Sendable, Hashable {
    /// From one day to another.
    case between(CalendarDay, CalendarDay)

    /// From a day onwards, with no end.
    case from(CalendarDay)

    /// Up to a day, with no start.
    case through(CalendarDay)

    /// The range as the search operators write it: `a..b`, `a..*` or `*..b`.
    package var text: String {
        switch self {
        case .between(let start, let end): "\(start)..\(end)"
        case .from(let start): "\(start)..*"
        case .through(let end): "*..\(end)"
        }
    }
}
