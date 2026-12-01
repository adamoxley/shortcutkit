import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct GlobalSearchTests {
    /// Spec: `GET /api/v4/{workspace-slug}/search` takes `query` (required unless `cursor` is sent), `entity_types` (a
    /// comma-separated list of epic, story, iteration, objective and doc), `limit` (1 to 100, default 10) and `cursor`,
    /// and no `fields`. It answers a page whose `entities` are `Epic`, `Story`, `Iteration`, `Objective` or `Doc`, each
    /// with an `entity_type` of its own kind.
    /// Observed against a live workspace: results come grouped by type, `{}` is 422 "At least one of `query` or
    /// `cursor` is required.", and a bogus type is 422 "Unsupported entity_types".
    /// Observed: Fixtures/search/mixed.first-page.json is the entity fixtures with `entity_type` added, and is not
    /// recorded.
    /// Discrepancy: none known.
    @Test func eachResultIsTheFullModelOfItsKind() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("search/mixed.first-page", in: .module))

        let page = try await testClient(transport).search.list("onboarding")

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/search", query: ["query": "onboarding"])
        #expect(page.items.count == 6)
        #expect(page.nextCursor == "search-cursor-two")
        #expect(page.total == 12)

        guard case .epic(let epic) = page.items[0] else {
            Issue.record("Expected an epic")
            return
        }
        guard case .story(let story) = page.items[1] else {
            Issue.record("Expected a story")
            return
        }
        guard case .iteration(let iteration) = page.items[2] else {
            Issue.record("Expected an iteration")
            return
        }
        guard case .objective(let objective) = page.items[3] else {
            Issue.record("Expected an objective")
            return
        }
        guard case .doc(let doc) = page.items[4] else {
            Issue.record("Expected a doc")
            return
        }

        #expect(epic.id.rawValue == 101)
        #expect(story.id.rawValue == 5001)
        #expect(iteration.id.rawValue == 701)
        #expect(objective.id.rawValue == 901)
        #expect(doc.title?.isEmpty == false)
    }

    @Test func aKindTheSDKDoesNotKnowIsReadAsUnknownAndDoesNotFailThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("search/mixed.first-page", in: .module))

        let page = try await testClient(transport).search.list("onboarding")

        #expect(page.items.last == .unknown(entityType: "label"))
    }

    @Test func typesAndALimitAreSentAndRepeatedTypesAreSentOnce() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("search/mixed.last-page", in: .module))

        _ = try await testClient(transport).search.list("is:epic owner:adam", in: [.epic, .doc, .epic], limit: 25)

        expectRequest(
            transport.requests.first,
            query: ["query": "is:epic owner:adam", "entity_types": "epic,doc", "limit": "25"]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only the cursor, or the API answers 422. This route
    /// has no `fields`, so the cursor stands alone.
    @Test func aLaterPageCarriesOnlyTheCursor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("search/mixed.last-page", in: .module))

        let page = try await testClient(transport).search.list(after: "search-cursor-two")

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/search", query: ["cursor": "search-cursor-two"]
        )
        #expect(page.items.count == 1)
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("search/mixed.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=search-cursor-two") == true }),
            reply: try .fixture("search/mixed.last-page", in: .module))

        var count = 0
        for try await _ in testClient(transport).search.all("onboarding", in: [.epic, .story], limit: 6) {
            count += 1
        }

        #expect(count == 7)
        expectRequest(
            transport.requests[0], query: ["query": "onboarding", "entity_types": "epic,story", "limit": "6"])
        expectRequest(transport.requests[1], query: ["cursor": "search-cursor-two"])
    }

    @Test func anEmptyQueryAnEmptyTypeListAndABadLimitAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "query", reason: "must not be empty"),
                    .init(name: "entity_types", reason: "must name at least one type"),
                    .init(name: "limit", reason: "must be between 1 and 100"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).search.list("   ", in: [], limit: 101)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func allThrowsTheSameValidationWhenItIsFirstRead() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "must not be empty")], response: nil)
        ) {
            for try await _ in testClient(transport).search.all("") {}
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedSearchMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Unsupported entity_types: bogus"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "GET", path: "/api/v4/acme/search", status: 422,
                    message: "Unsupported entity_types: bogus"))
        ) {
            _ = try await testClient(transport).search.list("x")
        }
    }
}
