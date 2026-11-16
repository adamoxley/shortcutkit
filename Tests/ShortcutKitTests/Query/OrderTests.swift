import Foundation
import ShortcutKit
import Testing

@Suite struct OrderTests {
    private enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
        case position
    }

    @Test func orderingAscendingIsSentAsTheFieldsNameAndAsc() {
        let order = Order<OrderField>.ascending(.updatedAt)

        #expect(
            order.queryItems == [
                URLQueryItem(name: "order_by", value: "updated_at"), URLQueryItem(name: "order_dir", value: "asc"),
            ])
    }

    @Test func orderingDescendingIsSentAsTheFieldsNameAndDesc() {
        let order = Order<OrderField>.descending(.position)

        #expect(
            order.queryItems == [
                URLQueryItem(name: "order_by", value: "position"), URLQueryItem(name: "order_dir", value: "desc"),
            ])
    }

    @Test func theDirectionAndTheFieldAreWhatWasGiven() {
        let order = Order(OrderField.position, .descending)

        #expect(order.field == .position)
        #expect(order.direction == .descending)
        #expect(order == .descending(.position))
        #expect(order != .ascending(.position))
    }

    @Test func aDirectionIsSentUnderTheNameTheAPIUses() {
        #expect(SortDirection.ascending.rawValue == "asc")
        #expect(SortDirection.descending.rawValue == "desc")
    }

    @Test func theEpicOrderingsAreTypedToTheirEndpoints() {
        #expect(Order<Epic.OrderField>.descending(.updatedAt).queryItems.first?.value == "updated_at")
        #expect(Order<Epic.Health.OrderField>.ascending(.createdAt).queryItems.first?.value == "created_at")
        #expect(Order<Epic.State.OrderField>.ascending(.position).queryItems.first?.value == "position")
    }
}
