import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryHistoryTests {
    private let story = Story.ID(5001)
    private let path = "/api/v4/acme/stories/5001/history"

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/history` takes `limit`, `cursor`, `fields` (the
    /// attributes to keep) and `order_dir`, and answers `changes`, each with `tx_id`, `timestamp`, `entity`,
    /// `attribute`, `adds` and `removes` required and `action` and `actor` optional. The list is named `changes`, not
    /// `entities`.
    /// Observed: Fixtures/stories/history.page.json, written from the spec shape and not recorded. Its third change has
    /// an invented attribute and a `vcs-identity:slim` actor to show that both are read without failing.
    /// Discrepancy: none. Validated against the live API.
    @Test func theChangesAreReadFromTheChangesList() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        let page = try await testClient(transport).stories(story).history.list()

        #expect(page.items.count == 3)
        #expect(page.total == 4)
        #expect(page.nextCursor == "history-cursor-two")
        #expect(page.items[0].attribute == .workflowState)
        #expect(page.items[0].action == .update)
        #expect(page.items[0].adds == [.number(500_000_330)])
        #expect(page.items[0].removes == [.number(500_000_329)])
        #expect(page.items[0].story.name == "Add a welcome step")
        expectRequest(transport.requests.first, method: "GET", path: path, query: [:])
    }

    /// Observed: Fixtures/stories/history.push.json is the `commits` change of a live story in the shortcutapp
    /// workspace, whose action is `push`.
    @Test func aPushedCommitIsAPushAction() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.push", in: .module))

        let page = try await testClient(transport).stories(story).history.list()

        #expect(page.items[0].attribute == .commits)
        #expect(page.items[0].action == .push)
    }

    @Test func whatWasAddedKeepsItsShape() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        let page = try await testClient(transport).stories(story).history.list()

        #expect(page.items[1].adds == [.object(["id": .number(801), "name": .string("design")])])
        #expect(page.items[1].action == .create)
    }

    @Test func anAttributeOrActorTheSDKDoesNotKnowIsStillRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        let page = try await testClient(transport).stories(story).history.list()

        #expect(page.items[2].attribute == .unknown("moon_phase"))
        #expect(page.items[2].attribute.rawValue == "moon_phase")
        #expect(page.items[2].action == nil)
        #expect(page.items[2].actor == .other(entityType: "vcs-identity:slim"))
        guard case .member(let member)? = page.items[0].actor else {
            Issue.record("Expected a member actor")
            return
        }
        #expect(member.name == "Ada Example")
    }

    @Test func theRequestSendsItsOptionsAndTheAttributeFilterAsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        _ = try await testClient(transport).stories(story).history.list(
            limit: 5, order: .descending, attributes: [.workflowState, .epic])

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_dir": "desc", "fields": "workflow_state,epic"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    /// The attribute filter is `fields`, so a later page sends it again.
    @Test func aNextPageSendsOnlyTheCursorAndTheAttributeFilter() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        _ = try await testClient(transport).stories(story).history.list(
            after: "history-cursor-two", attributes: [.workflowState])

        expectRequest(
            transport.requests.first,
            path: path,
            query: ["cursor": "history-cursor-two", "fields": "workflow_state"])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/history.page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=history-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":4,"total_pages":2,"changes":[]}"#))

        var count = 0
        for try await _ in testClient(transport).stories(story).history.all(limit: 3, attributes: [.labels]) {
            count += 1
        }

        #expect(count == 3)
        expectRequest(transport.requests[0], query: ["limit": "3", "fields": "labels"])
        expectRequest(transport.requests[1], query: ["cursor": "history-cursor-two", "fields": "labels"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).history.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyAttributeFilterIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "fields", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).history.list(attributes: [])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999/history", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).history.list()
        }
    }

    // MARK: - Many stories

    /// Spec: `GET /api/v4/{workspace-slug}/stories/history` requires `ids`, a comma-separated list of at most 100
    /// stories, and otherwise takes the same parameters and answers the same page.
    /// Observed: Fixtures/stories/history.page.json is used as the response, not recorded.
    /// Discrepancy: none. Validated against the live API.
    @Test func manyStoriesAreAskedForInOneRequest() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        let page = try await testClient(transport).stories.history(of: [Story.ID(5001), Story.ID(5002)]).list(
            attributes: [.team])

        #expect(page.items.count == 3)
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/history",
            query: ["ids": "5001,5002", "fields": "team"])
    }

    @Test func aNextPageOfManyStoriesSendsOnlyTheCursorAndTheAttributeFilter() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/history.page", in: .module))

        _ = try await testClient(transport).stories.history(of: [Story.ID(5001)]).list(
            after: "history-cursor-two", attributes: [.team])

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/history",
            query: ["cursor": "history-cursor-two", "fields": "team"])
    }

    @Test func noStoriesOrMoreThanAHundredAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let tooMany = (1...101).map { Story.ID($0) }

        for ids in [[], tooMany] {
            await #expect(
                throws: ShortcutError.validation(
                    fields: [.init(name: "ids", reason: "must be 1 to 100 stories")], response: nil)
            ) {
                _ = try await testClient(transport).stories.history(of: ids).list()
            }
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func everyAttributeTheSpecListsRoundTrips() {
        let names = [
            "archived", "blocked", "blocker", "branches", "checklist_items", "commits", "completed",
            "custom_field_values", "deadline", "description", "epic", "estimate", "followers", "iterations", "labels",
            "mentioned_members", "name", "owners", "parent_story", "project", "requester", "started", "story_links",
            "story_type", "team", "workflow_state",
        ]

        for name in names {
            let attribute = StoryHistory.Attribute(rawValue: name)
            #expect(attribute.rawValue == name)
            if case .unknown = attribute {
                Issue.record("\(name) should be a known attribute")
            }
        }
    }
}
