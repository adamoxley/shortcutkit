import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryLinkTests {
    private let fullFields =
        "id,subject,verb,"
        + "object,created_at,updated_at,uri"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/story-links` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `StoryLink`. No field is nullable.
    /// Observed: Fixtures/story-links/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        let page = try await testClient(transport).storyLinks.list()

        #expect(page.items.map(\.subject.id) == [Story.ID(5001), Story.ID(5003)])
        #expect(page.nextCursor == "link-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/story-links", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        let page = try await testClient(transport).storyLinks.list(.full)

        #expect(page.items[0].verb == .blocks)
        #expect(page.items[0].object.name == "Ship onboarding")
        #expect(page.items[1].verb == .relatesTo)
        #expect(page.items[1].subject.name == "Fix the sign-up bug")

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        _ = try await testClient(transport).storyLinks.list(limit: 5, order: .descending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "desc", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        _ = try await testClient(transport).storyLinks.list(after: "link-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/story-links",
            query: ["cursor": "link-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("story-links/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=link-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [Story.ID] = []
        for try await link in testClient(transport).storyLinks.all(limit: 2) {
            names.append(link.subject.id)
        }

        #expect(names == [Story.ID(5001), Story.ID(5003)])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "link-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        let page = try await testClient(transport).storyLinks.list(StoryLinkVerb.self)

        #expect(page.items.map(\.verb) == [.blocks, .relatesTo])
        expectRequest(transport.requests.first, query: ["fields": "id,verb"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).storyLinks.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../stories/{story-public-id}/story-links` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `StoryLink`.
    /// Observed: Fixtures/story-links/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysLinksAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).storyLinks.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/story-links",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/story-links/{story-link-public-id}` answers `{"entity": StoryLink}` and takes
    /// no `fields` parameter.
    /// Observed: Fixtures/story-links/entity.json, written from the spec shape and not recorded. A live workspace
    /// answers any `fields` on this route with 400 `{"errors":{"fields":"disallowed-key"}}`.
    /// Discrepancy: none known once no `fields` is sent.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/entity", in: .module))

        let link = try await testClient(transport).storyLinks(StoryLink.ID(701)).get(.full)

        #expect(link.subject.id == Story.ID(5001))
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/story-links/701", query: [:]
        )
    }

    @Test func gettingOneAsAModelOfYourOwnSendsNoFieldsEither() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/entity", in: .module))

        let link = try await testClient(transport).storyLinks(StoryLink.ID(701)).get(StoryLinkVerb.self)

        #expect(link.verb == .blocks)
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/story-links/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).storyLinks(StoryLink.ID(1)).get()
        }
    }

    // MARK: - Verb

    /// Spec: `StoryLinkSlim.verb` is a free string, while `StoryLink.verb` lists `blocks`, `duplicates` and
    /// `relates to`.
    /// Observed: a scripted embedded link with a verb the spec does not list.
    /// Discrepancy: not yet checked against a live response.
    @Test func aVerbTheSpecDoesNotListDecodesAndEncodesBackUnchanged() throws {
        let story =
            #"{"id":1,"name":"A","app_url":"https://app.shortcut.com/acme/story/1","uri":"https://api.app.shortcut.com/api/v4/acme/stories/1"}"#
        let json =
            #"{"id":9,"subject":\#(story),"verb":"is blocked by","object":\#(story),"uri":"https://api.app.shortcut.com/api/v4/acme/story-links/9"}"#

        let link = try ResponseDecoder.make().decode(StoryLink.Slim.self, from: Data(json.utf8))

        #expect(link.verb == .unknown("is blocked by"))
        #expect(link.verb.rawValue == "is blocked by")
        #expect(StoryLink.Verb(rawValue: "relates to") == .relatesTo)
    }
}

/// A model of the tests' own: just a story link's verb.
@Entity(StoryLink.Field.self)
private struct StoryLinkVerb {
    let id: StoryLink.ID
    let verb: StoryLink.Verb
}
