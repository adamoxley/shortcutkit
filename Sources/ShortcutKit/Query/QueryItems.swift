import Foundation

/// Query items that many operations share, so no resource builds them by hand.
package enum QueryItems {
    /// The `order_by` and `order_dir` items for ordering by `field`.
    package static func ordering(by field: String, _ direction: SortDirection) -> [URLQueryItem] {
        [URLQueryItem(name: "order_by", value: field), URLQueryItem(name: "order_dir", value: direction.queryValue)]
    }
}
