import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryExternalLinksTests {
    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/external-links` takes `limit`, `cursor`,
    /// `order_by` (`value`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `ExternalLink`.
    /// Observed: Fixtures/stories/external-links.first-page.json, recorded from the sandbox. `fields` is
    /// `entity_type` or `value`, and the API sends both whatever is asked, so the SDK leaves it out. A story with no
    /// links answers an empty page, and an unknown story is 404.
    /// Discrepancy: none.
    @Test func aStorysExternalLinksAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/external-links.first-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).externalLinks.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/stories/701/external-links", query: [:])
        #expect(page.items.map(\.value.absoluteString) == ["https://example.com/ref/20"])
        #expect(page.nextCursor == "links-two")
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/external-links.first-page", in: .module))

        _ = try await testClient(transport).stories(Story.ID(701)).externalLinks.list(
            limit: 5, order: .descending(.value))

        expectRequest(transport.requests.first, query: ["limit": "5", "order_by": "value", "order_dir": "desc"])
    }

    @Test func aLaterPageCarriesOnlyTheCursor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/external-links.last-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).externalLinks.list(after: "links-two")

        expectRequest(transport.requests.first, query: ["cursor": "links-two"])
        #expect(page.items.map(\.value.host) == ["github.com"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/external-links.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=links-two") == true }),
            reply: try .fixture("stories/external-links.last-page", in: .module))

        var hosts: [String] = []
        for try await link in testClient(transport).stories(Story.ID(701)).externalLinks.all(limit: 1) {
            hosts.append(link.value.host ?? "")
        }

        #expect(hosts == ["example.com", "github.com"])
        expectRequest(transport.requests[0], query: ["limit": "1"])
        expectRequest(transport.requests[1], query: ["cursor": "links-two"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(701)).externalLinks.list(limit: 101)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999/external-links", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).externalLinks.list()
        }
    }
}
