import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct RecentlyViewedTests {
    private let path = "/api/v4/acme/recently-viewed"

    /// Spec: `GET /api/v4/{workspace-slug}/recently-viewed`, operation `listRecentlyViewedEntities`, takes `limit` (1 to
    /// 100, default 10), `cursor` and `entity_types` (story, epic, iteration, objective, doc), and no `fields`. It
    /// answers a page of `RecentView`: `last_viewed_at` and an entity that is a `StorySlim`, `EpicSlim`,
    /// `IterationSlim`, `ObjectiveSlim` or `DocSlim`.
    /// Observed against a live workspace: `fields` is 400 `disallowed-key`, an unknown type is 422 "Unsupported
    /// entity_types", a limit of 0 or 101 is 400, and a type with no views is an empty page.
    /// Observed: Fixtures/recently-viewed/list.first-page.json is written from the spec shape and is not recorded.
    /// Discrepancy: none known.
    @Test func eachItemIsTheSlimModelOfItsKindWithTheTimeItWasViewed() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.first-page", in: .module))

        let page = try await testClient(transport).recentlyViewed.list()

        expectRequest(transport.requests.first, method: "GET", path: path, query: [:])
        #expect(page.items.count == 6)
        #expect(page.nextCursor == "viewed-cursor-two")
        #expect(page.total == 7)

        guard
            case .story(let story) = page.items[0].entity,
            case .epic(let epic) = page.items[1].entity,
            case .iteration(let iteration) = page.items[2].entity,
            case .objective(let objective) = page.items[3].entity,
            case .doc(let doc) = page.items[4].entity
        else {
            Issue.record("Expected a story, epic, iteration, objective and doc")
            return
        }

        #expect(story.id.rawValue == 5001)
        #expect(epic.name == "Launch the new onboarding")
        #expect(iteration.id.rawValue == 701)
        #expect(objective.id.rawValue == 901)
        #expect(doc.title == "Onboarding plan")
        #expect(page.items[0].lastViewedAt > page.items[1].lastViewedAt)
    }

    @Test func aKindTheSDKDoesNotKnowIsReadAsUnknownAndDoesNotFailThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.first-page", in: .module))

        let page = try await testClient(transport).recentlyViewed.list()

        #expect(page.items.last?.entity == .unknown(entityType: "label:slim"))
    }

    /// Observed: Fixtures/recently-viewed/list.recorded.json was recorded from a live workspace, then redacted.
    /// Discrepancy: none.
    @Test func aRecordedResponseDecodes() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.recorded", in: .module))

        let page = try await testClient(transport).recentlyViewed.list()

        guard case .objective(let objective) = page.items.first?.entity else {
            Issue.record("Expected an objective")
            return
        }
        #expect(objective.id.rawValue == 26)
        #expect(page.nextCursor == nil)
    }

    /// Spec: `title` of a `DocSlim` is a required string of 1 to 256 characters.
    /// Observed: Fixtures/recently-viewed/list.untitled-doc.json is redacted from a live response, in which the API sent
    /// `"title": null` for an untitled doc.
    /// Discrepancy: the API sends null for the title of an untitled doc, so `title` is optional.
    @Test func anUntitledDocDecodesWithANilTitle() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.untitled-doc", in: .module))

        let page = try await testClient(transport).recentlyViewed.list(in: [.doc])

        guard case .doc(let doc) = page.items.first?.entity else {
            Issue.record("Expected a doc")
            return
        }
        #expect(doc.title == nil)
    }

    /// Observed: Fixtures/recently-viewed/list.recorded-iteration.json was recorded from the sandbox with
    /// `entity_types=iteration`, then redacted. The entity is `iteration:slim` with an integer `id`, `name`, `app_url`
    /// and `uri`, which is the shape of the spec's `IterationSlim`.
    /// Discrepancy: none.
    @Test func aRecordedIterationViewDecodes() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.recorded-iteration", in: .module))

        let page = try await testClient(transport).recentlyViewed.list(in: [.iteration])

        guard case .iteration(let iteration) = page.items.first?.entity else {
            Issue.record("Expected an iteration")
            return
        }
        #expect(iteration.id.rawValue == 78)
        #expect(iteration.name == "Sandbox iteration")
        #expect(page.nextCursor == nil)
    }

    @Test func typesAndALimitAreSentAndRepeatedTypesAreSentOnce() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.last-page", in: .module))

        _ = try await testClient(transport).recentlyViewed.list(in: [.epic, .doc, .epic], limit: 25)

        expectRequest(transport.requests.first, query: ["entity_types": "epic,doc", "limit": "25"])
    }

    /// Known behaviour: a request that carries a cursor may carry only the cursor, or the API answers 422.
    @Test func aLaterPageCarriesOnlyTheCursor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("recently-viewed/list.last-page", in: .module))

        let page = try await testClient(transport).recentlyViewed.list(after: "viewed-cursor-two")

        expectRequest(transport.requests.first, method: "GET", path: path, query: ["cursor": "viewed-cursor-two"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsTheCursorToTheLastPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") == true }),
            reply: try .fixture("recently-viewed/list.last-page", in: .module))
        transport.script(.init(), reply: try .fixture("recently-viewed/list.first-page", in: .module))

        var count = 0
        for try await _ in testClient(transport).recentlyViewed.all() {
            count += 1
        }

        #expect(count == 7)
    }

    @Test func aLimitOutsideTheRangeAndNoTypesAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let recent = testClient(transport).recentlyViewed

        await #expect(throws: ShortcutError.self) { _ = try await recent.list(limit: 0) }
        await #expect(throws: ShortcutError.self) { _ = try await recent.list(limit: 101) }
        await #expect(throws: ShortcutError.self) { _ = try await recent.list(in: []) }
        #expect(transport.requests.isEmpty)
    }
}
