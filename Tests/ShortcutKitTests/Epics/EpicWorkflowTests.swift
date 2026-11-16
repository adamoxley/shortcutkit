import Foundation
import ShortcutKit
import Testing

@Suite struct EpicWorkflowTests {
    private let workflowFields = "id,default_epic_state,epic_states"
    private let stateFields = "id,name,type"

    /// Spec: `GET /api/v4/{workspace-slug}/epic-workflow` answers `{"entity": {...}}` with the workflow's states embedded.
    /// Observed: Fixtures/epics/workflow.ok.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. The state `type` values are unconfirmed, and the fixture's
    /// `paused` is invented to show that an unrecognised type decodes to `.unknown`.
    @Test func theWorkflowDecodesWithItsDefaultStateAndItsStates() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/workflow.ok", in: .module))

        let workflow = try await testClient(transport).epics.workflow()

        #expect(workflow.id.rawValue == 6001)
        #expect(workflow.defaultState?.name == "To Do")
        #expect(workflow.defaultState?.kind == .unstarted)

        let states = try #require(workflow.states)
        #expect(states.total == 3)
        #expect(states.items.map(\.name) == ["To Do", "In Progress", "Parked"])
        #expect(states.items.map(\.position) == [1, 2, 3])
        #expect(states.items[0].color == "#cccccc")
        #expect(states.items[1].color == nil)
        #expect(states.items[2].kind == .unknown("paused"))

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epic-workflow",
            query: ["fields": workflowFields])
    }

    @Test func aPageOfStatesDecodesAndCarriesTheNextCursor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        let page = try await testClient(transport).epics.states()

        #expect(page.items.map(\.id.rawValue) == [7000, 7001])
        #expect(page.items.map(\.kind) == [.unstarted, .started])
        #expect(page.total == 3)
        #expect(page.nextCursor == "states-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epic-workflow/states",
            query: ["fields": stateFields])
    }

    @Test func theStatesRequestSendsItsOptions() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        _ = try await testClient(transport).epics.states(limit: 10, order: .ascending(.position))

        expectRequest(
            transport.requests.first,
            query: ["limit": "10", "order_by": "position", "order_dir": "asc", "fields": stateFields]
        )
    }

    @Test func aNextPageOfStatesSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        _ = try await testClient(transport).epics.states(after: "states-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epic-workflow/states",
            query: ["cursor": "states-cursor-two", "fields": stateFields]
        )
    }

    @Test(arguments: [0, -1, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            _ = try await testClient(transport).epics.states(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aStateTypeRoundTripsToTheStringItCameFrom() throws {
        let encoded = try JSONEncoder().encode(Epic.State.Kind.unknown("paused"))

        #expect(String(bytes: encoded, encoding: .utf8) == #""paused""#)
    }

    @Test func aMissingWorkflowMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics.workflow()
        }
    }
}
