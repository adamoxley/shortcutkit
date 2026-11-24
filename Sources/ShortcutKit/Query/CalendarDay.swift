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

    /// A day from its parts. The parts are not checked against the calendar: a search with a day that does not exist,
    /// such as `2026-02-31`, throws ``ShortcutError/validation(fields:response:)`` before anything is sent.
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

    /// Whether the day exists in the Gregorian calendar, with a four-digit year.
    package var exists: Bool {
        guard (1...9999).contains(year), (1...12).contains(month), day >= 1 else {
            return false
        }

        let isLeapYear = year.isMultiple(of: 4) && (!year.isMultiple(of: 100) || year.isMultiple(of: 400))
        let lengths = [31, isLeapYear ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

        return day <= lengths[month - 1]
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
