import Foundation
import ShortcutKit
import Testing

@Suite struct QueryItemsTests {
    @Test(arguments: [1, 50, 100])
    func aLimitInsideTheRangeIsSent(value: Int) throws {
        let limit = try Limit(value)

        #expect(limit.queryItem == URLQueryItem(name: "limit", value: String(value)))
    }

    @Test(arguments: [0, -1, 101, 1000])
    func aLimitOutsideTheRangeIsRejectedBeforeAnythingIsSent(value: Int) {
        #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            _ = try Limit(value)
        }
    }

    @Test func theRangeAndTheMessageFollowTheEndpoint() throws {
        #expect(try Limit(250, in: 1...250).value == 250)

        #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 250")],
                response: nil
            )
        ) {
            _ = try Limit(251, in: 1...250)
        }
    }

    @Test(arguments: [
        (SortDirection.ascending, "asc"),
        (SortDirection.descending, "desc"),
    ])
    func orderingIsSentAsAFieldAndADirection(direction: SortDirection, value: String) {
        let items = QueryItems.ordering(by: "updated_at", direction)

        #expect(
            items == [
                URLQueryItem(name: "order_by", value: "updated_at"), URLQueryItem(name: "order_dir", value: value),
            ])
    }
}
