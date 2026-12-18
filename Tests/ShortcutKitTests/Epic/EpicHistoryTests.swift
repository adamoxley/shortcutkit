import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicHistoryTests {
    private let epic = Epic.ID(101)
    private let path = "/api/v4/acme/epics/101/history"

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/history` takes `limit`, `cursor`, `fields` (the
    /// attributes to keep) and `order_dir`, and answers `changes`, each with `tx_id`, `timestamp`, `entity`,
    /// `attribute`, `adds` and `removes` required and `action` and `actor` optional. The list is named `changes`, not
    /// `entities`.
    /// Observed: Fixtures/epics/history.page.json, written from the spec shape and not recorded. Its third change has
    /// an invented attribute and a `vcs-identity:slim` actor to show that both are read without failing.
    /// Discrepancy: none known.
    @Test func theChangesAreReadFromTheChangesList() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        let page = try await testClient(transport).epics(epic).history.list()

        #expect(page.items.count == 3)
        #expect(page.total == 4)
        #expect(page.nextCursor == "history-cursor-two")
        #expect(page.items[0].attribute == .epicState)
        #expect(page.items[0].action == .update)
        #expect(page.items[0].adds == [.number(500_000_003)])
        #expect(page.items[0].removes == [.number(500_000_002)])
        #expect(page.items[0].epic.name == "Launch the new onboarding")
        expectRequest(transport.requests.first, method: "GET", path: path, query: [:])
    }

    /// Observed: Fixtures/epics/history.live.json, the changes of two sandbox epics as the API sent them from
    /// `GET /epics/history?ids=46,47`, with `bulk-update` actions and every attribute the spec lists.
    @Test func aRecordedHistoryReadsWithEveryAttributeKnown() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.live", in: .module))

        let page = try await testClient(transport).epics.history(of: [Epic.ID(46), Epic.ID(47)]).list(limit: 50)

        #expect(page.items.count == 29)
        #expect(page.items.contains { $0.action == .bulkUpdate })
        #expect(
            page.items.allSatisfy {
                if case .unknown = $0.attribute { false } else { true }
            })
    }

    @Test func whatWasAddedKeepsItsShape() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        let page = try await testClient(transport).epics(epic).history.list()

        #expect(page.items[1].adds == [.object(["id": .number(801), "name": .string("design")])])
        #expect(page.items[1].action == .create)
    }

    @Test func anAttributeOrActorTheSDKDoesNotKnowIsStillRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        let page = try await testClient(transport).epics(epic).history.list()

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
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        _ = try await testClient(transport).epics(epic).history.list(
            limit: 5, order: .descending, attributes: [.epicState, .labels])

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_dir": "desc", "fields": "epic_state,labels"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    /// The attribute filter is `fields`, so a later page sends it again.
    @Test func aNextPageSendsOnlyTheCursorAndTheAttributeFilter() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        _ = try await testClient(transport).epics(epic).history.list(
            after: "history-cursor-two", attributes: [.epicState])

        expectRequest(
            transport.requests.first,
            path: path,
            query: ["cursor": "history-cursor-two", "fields": "epic_state"])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/history.page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=history-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":4,"total_pages":2,"changes":[]}"#))

        var count = 0
        for try await _ in testClient(transport).epics(epic).history.all(limit: 3, attributes: [.labels]) {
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
            _ = try await testClient(transport).epics(epic).history.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyAttributeFilterIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "fields", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).history.list(attributes: [])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/epics/999/history", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).history.list()
        }
    }

    // MARK: - Many epics

    /// Spec: `GET /api/v4/{workspace-slug}/epics/history` requires `ids`, a comma-separated list of at most 100
    /// epics, and otherwise takes the same parameters and answers the same page.
    /// Observed: Fixtures/epics/history.page.json is used as the response, not recorded.
    /// Discrepancy: none known.
    @Test func manyEpicsAreAskedForInOneRequest() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        let page = try await testClient(transport).epics.history(of: [Epic.ID(101), Epic.ID(102)]).list(
            attributes: [.teams])

        #expect(page.items.count == 3)
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/history",
            query: ["ids": "101,102", "fields": "teams"])
    }

    @Test func aNextPageOfManyEpicsSendsOnlyTheCursorAndTheAttributeFilter() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/history.page", in: .module))

        _ = try await testClient(transport).epics.history(of: [Epic.ID(101)]).list(
            after: "history-cursor-two", attributes: [.teams])

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epics/history",
            query: ["cursor": "history-cursor-two", "fields": "teams"])
    }

    @Test func noEpicsOrMoreThanAHundredAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let tooMany = (1...101).map { Epic.ID($0) }

        for ids in [[], tooMany] {
            await #expect(
                throws: ShortcutError.validation(
                    fields: [.init(name: "ids", reason: "must be 1 to 100 epics")], response: nil)
            ) {
                _ = try await testClient(transport).epics.history(of: ids).list()
            }
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func everyAttributeTheSpecListsRoundTrips() {
        let names = [
            "archived", "completed", "deadline", "description", "epic_state", "followers", "healths", "labels", "name",
            "objectives", "owners", "planned_start_date", "requester", "started", "stories", "teams",
        ]

        for name in names {
            let attribute = EpicHistory.Attribute(rawValue: name)
            #expect(attribute.rawValue == name)
            if case .unknown = attribute {
                Issue.record("\(name) should be a known attribute")
            }
        }
    }
}
