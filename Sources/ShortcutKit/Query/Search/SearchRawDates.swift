import Foundation

/// Checks the date operators in a raw query, because the API ignores a date it cannot read and returns everything.
package enum SearchRawDates {
    private static let operators: Set<String> = ["created", "updated", "completed", "moved", "started", "due"]

    /// Why a date operator in the query has a value the API would not read, or `nil` when every one is readable. Terms
    /// for other operators, and a value in quotes, are not looked at.
    package static func problem(in query: String) -> String? {
        for token in tokens(of: query) {
            let term = token.hasPrefix("-") ? String(token.dropFirst()) : token

            guard let colon = term.firstIndex(of: ":") else {
                continue
            }

            let name = String(term[..<colon])
            let value = String(term[term.index(after: colon)...])

            guard operators.contains(name), !value.hasPrefix("\"") else {
                continue
            }

            if !isReadable(value, allowsTomorrow: name == "due") {
                return "\(name):\(value) is not a day, a range of days, or a relative day"
            }
        }

        return nil
    }

    private static func tokens(of query: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var isQuoted = false

        for character in query {
            if character == "\"" {
                isQuoted.toggle()
            }

            if character.isWhitespace && !isQuoted {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
            } else {
                current.append(character)
            }
        }

        if !current.isEmpty {
            tokens.append(current)
        }

        return tokens
    }

    private static func isReadable(_ value: String, allowsTomorrow: Bool) -> Bool {
        let ends = value.components(separatedBy: "..")

        switch ends.count {
        case 1:
            return isDay(ends[0], allowsTomorrow: allowsTomorrow)
        case 2:
            let (start, end) = (ends[0], ends[1])

            if start == "*" || end == "*" {
                return start != end && isDay(start == "*" ? end : start, allowsTomorrow: allowsTomorrow)
            }

            return isDay(start, allowsTomorrow: allowsTomorrow) && isDay(end, allowsTomorrow: allowsTomorrow)
        default:
            return false
        }
    }

    private static func isDay(_ text: String, allowsTomorrow: Bool) -> Bool {
        if text == "today" || text == "yesterday" || (allowsTomorrow && text == "tomorrow") {
            return true
        }

        let parts = text.split(separator: "-", omittingEmptySubsequences: false)

        guard parts.count == 3, parts.map(\.count) == [4, 2, 2], parts.allSatisfy({ $0.allSatisfy(\.isASCII) }),
            let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2])
        else {
            return false
        }

        return CalendarDay(year: year, month: month, day: day).exists
    }
}
