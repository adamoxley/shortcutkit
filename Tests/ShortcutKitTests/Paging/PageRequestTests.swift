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

@Suite struct PageRequestTests {
    // MARK: - What each request carries

    @Test func aFirstPageCarriesTheCallersParametersAndFields() async throws {
        let transport = scriptedTransport()

        _ = try await makeClient(transport).perform(firstPage())

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/items",
            query: ["limit": "25", "order_by": "updated_at", "filter": "exclude_archived", "fields": "id,name"]
        )
    }

    @Test func aNextPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = scriptedTransport()
        let client = makeClient(transport)

        let first = try await client.perform(firstPage())
        let cursor = try #require(first.nextCursor)
        _ = try await client.perform(firstPage().next(cursor: cursor))

        #expect(transport.requests.count == 2)
        expectRequest(
            transport.requests.last, method: "GET", path: "/api/v4/acme/items",
            query: ["cursor": "abc123", "fields": "id,name"])
    }

    @Test func aNextPageOfANextPageStillCarriesOnlyTheCursorAndFields() async throws {
        let transport = scriptedTransport()
        let client = makeClient(transport)

        _ = try await client.perform(firstPage().next(cursor: "one").next(cursor: "two"))

        expectRequest(transport.requests.first, query: ["cursor": "two", "fields": "id,name"])
    }

    @Test func aNextPageSendsTheCarriedParametersAgainAndNamesTheCursorAsTheListAsksFor() async throws {
        let transport = scriptedTransport()
        let request = PageRequest<SampleItem>(
            path: "/agent-sessions",
            parameters: [URLQueryItem(name: "order_by", value: "updated_at")],
            fields: nil,
            carrying: [URLQueryItem(name: "entity_type", value: "story"), URLQueryItem(name: "entity_id", value: "7")],
            cursorName: "after"
        )

        _ = try await makeClient(transport).perform(request)
        _ = try await makeClient(transport).perform(request.next(cursor: "9").next(cursor: "10"))

        expectRequest(
            transport.requests.first,
            query: ["entity_type": "story", "entity_id": "7", "order_by": "updated_at"])
        expectRequest(
            transport.requests.last,
            query: ["entity_type": "story", "entity_id": "7", "after": "10"])
    }

    @Test func aNextPageKeepsThePathAndScope() async throws {
        let transport = scriptedTransport()
        let request = PageRequest<SampleItem>(
            path: "/members",
            parameters: [URLQueryItem(name: "limit", value: "5")],
            fields: SampleItem.fieldsQuery,
            scope: .baseURL
        )

        _ = try await makeClient(transport).perform(request.next(cursor: "x"))

        expectRequest(transport.requests.first, path: "/api/v4/members", query: ["cursor": "x", "fields": "id,name"])
    }

    @Test func theCursorIsSentAsGivenAndNotAlteredByTheCallersParameters() {
        let request = firstPage().next(cursor: "a+b==")

        #expect(request.queryItems.map(\.name) == ["cursor", "fields"])
        #expect(request.queryItems.first?.value == "a+b==")
    }

    // MARK: - Why the rule exists

    /// Spec: when `cursor` is sent, it and an optional `fields` must be the only parameters.
    /// Observed: the live API answers such a request with a 422. The body here is invented, because the spec declares
    /// no error body; only the status is from that earlier observation.
    /// Discrepancy: none known. This shows what breaking the rule looks like, and that `PageRequest` cannot do it.
    @Test func aCursorRequestWithAnExtraParameterIsRejectedWithA422() async throws {
        struct BrokenRequest: APIRequest {
            typealias Response = Page<SampleItem>
            var method: HTTPMethod { .get }
            var path: String { "/items" }
            var queryItems: [URLQueryItem] {
                [URLQueryItem(name: "cursor", value: "abc"), URLQueryItem(name: "limit", value: "25")]
            }
        }

        let transport = MockTransport()
        transport.script(
            .init(), reply: try .fixture("examples/cursor-with-extra-parameters.422", in: .module, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "GET", path: "/api/v4/acme/items", status: 422, message: "cursor must be the only parameter"
                ))
        ) {
            _ = try await makeClient(transport).perform(BrokenRequest())
        }
    }

    // MARK: - Helpers

    private func firstPage() -> PageRequest<SampleItem> {
        PageRequest(
            path: "/items",
            parameters: [
                URLQueryItem(name: "limit", value: "25"),
                URLQueryItem(name: "order_by", value: "updated_at"),
                URLQueryItem(name: "filter", value: "exclude_archived"),
            ],
            fields: SampleItem.fieldsQuery
        )
    }

    private func scriptedTransport() -> MockTransport {
        let transport = MockTransport()
        transport.script(.init(), reply: try! .fixture("examples/page.first", in: .module))
        return transport
    }

    private func makeClient(_ transport: MockTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }
}
