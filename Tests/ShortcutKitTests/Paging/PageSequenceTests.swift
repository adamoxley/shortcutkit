import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

private struct SampleItem: Decodable, Equatable, Sendable {
    let id: Int
    let name: String?

    static let fieldsQuery = URLQueryItem(name: "fields", value: "id,name")

    enum CodingKeys: String, CodingKey { case id, name }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = container.lenient(.name)
    }
}

@Suite struct PageSequenceTests {
    /// Spec: a list is walked with `cursor`, and `next_page_url` is absent on the last page.
    /// Observed: Fixtures/examples/page.first, page.second and page.last, written from the spec shape, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aThreePageListYieldsEveryItemInOrderAndAsksForEachPageByCursor() async throws {
        let transport = threePageTransport()
        let sequence = PageSequence(request: firstPage(), client: makeClient(transport))

        var ids: [Int] = []
        for try await item in sequence {
            ids.append(item.id)
        }

        #expect(ids == [1, 2, 3, 4, 5])
        #expect(transport.requests.count == 3)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": "id,name"])
        expectRequest(transport.requests[1], query: ["cursor": "abc123", "fields": "id,name"])
        expectRequest(transport.requests[2], query: ["cursor": "def456", "fields": "id,name"])
    }

    @Test func aPageIsOnlyFetchedOnceTheItemsBeforeItHaveBeenRead() async throws {
        let transport = threePageTransport()
        var iterator = PageSequence(request: firstPage(), client: makeClient(transport)).makeAsyncIterator()

        #expect(transport.requests.count == 0)

        #expect(try await iterator.next()?.id == 1)
        #expect(try await iterator.next()?.id == 2)
        #expect(transport.requests.count == 1)

        #expect(try await iterator.next()?.id == 3)
        #expect(transport.requests.count == 2)
    }

    @Test func aFailureOnPageTwoIsThrownAndNoThirdRequestIsSent() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("examples/page.first", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=abc123") == true }),
            reply: .json(#"{"message":"down"}"#, status: 500))
        var iterator = PageSequence(request: firstPage(), client: makeClient(transport)).makeAsyncIterator()

        #expect(try await iterator.next()?.id == 1)
        #expect(try await iterator.next()?.id == 2)

        await #expect(
            throws: ShortcutError.server(.init(method: "GET", path: "/api/v4/acme/items", status: 500, message: "down"))
        ) {
            _ = try await iterator.next()
        }

        #expect(transport.requests.count == 2)
        #expect(try await iterator.next() == nil)
        #expect(transport.requests.count == 2)
    }

    @Test func cancellingMidIterationStopsFurtherRequests() async throws {
        let transport = threePageTransport()
        let sequence = PageSequence(request: firstPage(), client: makeClient(transport))

        let task = Task {
            var count = 0

            for try await _ in sequence {
                count += 1

                if count == 2 {
                    withUnsafeCurrentTask { $0?.cancel() }
                }
            }

            return count
        }

        await #expect(throws: CancellationError.self) {
            _ = try await task.value
        }

        #expect(transport.requests.count == 1)
    }

    @Test func aListWithNoItemsAndNoNextPageYieldsNothing() async throws {
        let sequence = PageSequence<SampleItem> { _ in try page(#"{"entities":[]}"#) }

        var count = 0
        for try await _ in sequence {
            count += 1
        }

        #expect(count == 0)
    }

    @Test func anEmptyPageThatHasANextCursorIsSkipped() async throws {
        let sequence = PageSequence<SampleItem> { cursor in
            switch cursor {
            case nil:
                try page(#"{"entities":[],"next_page_url":"https://x.test/items?cursor=one"}"#)
            default:
                try page(#"{"entities":[{"id":9,"name":"Nine"}]}"#)
            }
        }

        var ids: [Int] = []
        for try await item in sequence {
            ids.append(item.id)
        }

        #expect(ids == [9])
    }

    @Test func aRepeatedCursorFailsInsteadOfLoopingForever() async throws {
        let sequence = PageSequence<SampleItem> { _ in
            try page(#"{"entities":[{"id":1,"name":"A"}],"next_page_url":"https://x.test/items?cursor=same"}"#)
        }

        var ids: [Int] = []

        await #expect(
            throws: ShortcutError.decoding(location: "next_page_url repeated the cursor it was requested with")
        ) {
            for try await item in sequence {
                ids.append(item.id)
            }
        }

        #expect(ids == [1])
    }

    @Test func theSequenceMakesNoClaimAboutBeingComplete() {
        let sequence = PageSequence<SampleItem> { _ in try page(#"{"entities":[]}"#) }
        let exposed = Mirror(reflecting: sequence.makeAsyncIterator()).children.compactMap(\.label)

        #expect(!exposed.contains { $0.localizedCaseInsensitiveContains("complete") })
    }

    // MARK: - Helpers

    private func firstPage() -> PageRequest<SampleItem> {
        PageRequest(
            path: "/items", parameters: [URLQueryItem(name: "limit", value: "2")], fields: SampleItem.fieldsQuery)
    }

    private func threePageTransport() -> MockTransport {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try! .fixture("examples/page.first", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=abc123") == true }),
            reply: try! .fixture("examples/page.second", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=def456") == true }),
            reply: try! .fixture("examples/page.last", in: .module))
        return transport
    }

    private func makeClient(_ transport: MockTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }
}

private func page(_ json: String) throws -> Page<SampleItem> {
    try JSONDecoder().decode(Page<SampleItem>.self, from: Data(json.utf8))
}
