import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

private struct SampleItem: Decodable, Sendable, Equatable {
    let id: Int
    let name: String
}

@Suite struct PageTests {
    /// Spec: an entity list response has `entities`, `current_items`, `current_page`, `total_items`, `total_pages` and
    /// `next_page_url`, which is absent on the last page.
    /// Observed: Fixtures/examples/page.first.json and page.last.json, written from the spec shape, not recorded.
    /// Discrepancy: not yet checked against a live response. In particular, that the cursor is the `cursor` query item
    /// of `next_page_url` is an assumption.
    @Test func aFirstPageDecodesItsItemsTotalAndNextCursor() throws {
        let page = try decode(fixture: "examples/page.first")

        #expect(page.items == [SampleItem(id: 1, name: "First"), SampleItem(id: 2, name: "Second")])
        #expect(page.total == 5)
        #expect(page.nextCursor == "abc123")
    }

    @Test func theLastPageHasNoNextCursor() throws {
        let page = try decode(fixture: "examples/page.last")

        #expect(page.items.count == 1)
        #expect(page.total == 5)
        #expect(page.nextCursor == nil)
    }

    @Test func theTotalComesFromTotalItemsNotFromTheItemsOnThePage() throws {
        let page = try decode(fixture: "examples/page.first")

        #expect(page.items.count == 2)
        #expect(page.total == 5)
    }

    @Test func aMissingTotalIsNil() throws {
        let page = try decode(json: #"{"entities":[{"id":1,"name":"A"}]}"#)

        #expect(page.total == nil)
    }

    @Test func anEmptyPageHasNoItemsAndNoCursor() throws {
        let page = try decode(json: #"{"entities":[],"total_items":0}"#)

        #expect(page.items.isEmpty)
        #expect(page.nextCursor == nil)
    }

    @Test func aCursorWithEncodedCharactersIsDecoded() throws {
        let page = try decode(json: #"{"entities":[],"next_page_url":"https://x.test/items?cursor=a%2Bb%3D%3D"}"#)

        #expect(page.nextCursor == "a+b==")
    }

    @Test(arguments: [
        #"{"entities":[],"next_page_url":"https://x.test/items"}"#,
        #"{"entities":[],"next_page_url":"https://x.test/items?other=1"}"#,
        #"{"entities":[],"next_page_url":"https://x.test/items?cursor="}"#,
    ])
    func aNextPageURLWithNoCursorFailsInsteadOfEndingTheList(json: String) {
        #expect(throws: DecodingError.self) {
            _ = try decode(json: json)
        }
    }

    @Test func aPageHasNoCompletenessFlag() throws {
        let page = try decode(fixture: "examples/page.last")
        let exposed = Mirror(reflecting: page).children.compactMap(\.label).sorted()

        #expect(exposed == ["items", "nextCursor", "total"])
    }

    @Test func aPageDecodesThroughAClient() async throws {
        struct ListRequest: APIRequest {
            typealias Response = Page<SampleItem>
            var method: HTTPMethod { .get }
            var path: String { "/items" }
        }

        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("examples/page.first", in: .module))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        let page = try await client.perform(ListRequest())

        #expect(page.nextCursor == "abc123")
    }

    @Test func aPageDecodingFailureReachesTheCallerAsADecodingError() async throws {
        struct ListRequest: APIRequest {
            typealias Response = Page<SampleItem>
            var method: HTTPMethod { .get }
            var path: String { "/items" }
        }

        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[],"next_page_url":"https://x.test/items"}"#))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        do {
            _ = try await client.perform(ListRequest())
            Issue.record("Expected a throw")
        } catch ShortcutError.decoding(let location) {
            #expect(location.contains("next_page_url"))
        }
    }

    /// Spec: the agent session lists name their items `data` and give the next cursor in `next_cursor`, which is
    /// `null` on the last page.
    @Test func aListThatNamesItsItemsDataAndGivesItsCursorDirectlyIsAPage() throws {
        let page = try decode(json: #"{"data":[{"id":1,"name":"a"},{"id":2,"name":"b"}],"next_cursor":"812"}"#)

        #expect(page.items.map(\.id) == [1, 2])
        #expect(page.nextCursor == "812")
    }

    @Test func aNullNextCursorEndsAListThatNamesItsItemsData() throws {
        let page = try decode(json: #"{"data":[{"id":1,"name":"a"}],"next_cursor":null}"#)

        #expect(page.items.count == 1)
        #expect(page.nextCursor == nil)
    }

    private func decode(fixture name: String) throws -> Page<SampleItem> {
        try ResponseDecoderForTests.decoder.decode(Page<SampleItem>.self, from: Fixture.data(named: name, in: .module))
    }

    private func decode(json: String) throws -> Page<SampleItem> {
        try ResponseDecoderForTests.decoder.decode(Page<SampleItem>.self, from: Data(json.utf8))
    }
}

private enum ResponseDecoderForTests {
    static let decoder = ResponseDecoder.make()
}
