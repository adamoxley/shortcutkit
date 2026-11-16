import Foundation

/// A page size, checked before anything is sent.
package struct Limit: Sendable {
    package let value: Int

    /// - Parameters:
    ///   - value: How many items a page holds.
    ///   - range: What the spec allows. Most lists take 1 to 100.
    /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `limit`, when the value is outside the range.
    package init(_ value: Int, in range: ClosedRange<Int> = 1...100) throws {
        guard range.contains(value) else {
            throw ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between \(range.lowerBound) and \(range.upperBound)")],
                response: nil
            )
        }

        self.value = value
    }

    package var queryItem: URLQueryItem {
        URLQueryItem(name: "limit", value: String(value))
    }
}
