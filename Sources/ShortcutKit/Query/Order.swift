import Foundation

/// How a list is ordered: by one of the fields its endpoint allows, in a direction.
///
/// ```swift
/// try await client.epics.list(order: .descending(.updatedAt))
/// ```
public struct Order<Field: OrderableField>: Sendable, Hashable {
    /// The field the list is ordered by.
    public let field: Field

    /// Which way it is ordered.
    public let direction: SortDirection

    public init(_ field: Field, _ direction: SortDirection) {
        self.field = field
        self.direction = direction
    }

    /// Smallest or oldest first.
    public static func ascending(_ field: Field) -> Order {
        Order(field, .ascending)
    }

    /// Largest or newest first.
    public static func descending(_ field: Field) -> Order {
        Order(field, .descending)
    }

    /// The `order_by` and `order_dir` query items.
    package var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "order_by", value: field.rawValue),
            URLQueryItem(name: "order_dir", value: direction.rawValue),
        ]
    }
}
