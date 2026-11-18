import Foundation
import ShortcutKit
import Testing

@Suite struct EpicWorkflowTests {
    private let slimStateFields = "id,name,type"

    // MARK: - The workflow

    /// Spec: `GET /api/v4/{workspace-slug}/epic-workflow` answers `{"entity": {...}}` with the workflow's states
    /// embedded. `EpicWorkflow` has no required fields and no nullable ones.
    /// Observed: Fixtures/epics/workflow.ok.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. The state `type` values are unconfirmed, and the fixture's
    /// `paused` is invented to show that an unrecognised type decodes to `.unknown`.
    @Test func theWorkflowHasNoSlimFormSoNoShapeGivesFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/workflow.ok", in: .module))

        let workflow = try await testClient(transport).epicWorkflow.get()

        let defaultState: Epic.State.Slim = workflow.defaultState
        #expect(workflow.id.rawValue == 6001)
        #expect(defaultState.name == "To Do")
        #expect(defaultState.kind == .unstarted)
        #expect(workflow.states.total == 3)
        #expect(workflow.states.items.map(\.name) == ["To Do", "In Progress", "Parked"])
        #expect(workflow.states.items.map(\.position) == [1, 2, 3])
        #expect(workflow.states.items[0].color == "#cccccc")
        #expect(workflow.states.items[1].color == nil)
        #expect(workflow.states.items[2].kind == .unknown("paused"))
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epic-workflow", query: [:])
    }

    @Test func theWorkflowFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":6001}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epicWorkflow.get()
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func fieldsAsksForOnlyThoseAndEveryPropertyButIDIsOptional() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"entity":{"id":6001,"default_epic_state":{"id":7000,"name":"To Do","type":"unstarted"}}}"#))

        let workflow = try await testClient(transport).epicWorkflow.get(.fields([.defaultState]))

        #expect(workflow.defaultState?.name == "To Do")
        #expect(workflow.states == nil)
        #expect(workflow.createdAt == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,default_epic_state"])
    }

    @Test func aWorkflowSelectionFailsWhenARequestedFieldIsMissing() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":6001}}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epicWorkflow.get(.fields([.defaultState]))
        }
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/workflow.ok", in: .module))

        let workflow = try await testClient(transport).epicWorkflow.get(WorkflowDates.self)

        #expect(workflow.updatedAt.timeIntervalSince1970 > 0)
        expectRequest(transport.requests.first, query: ["fields": "id,updated_at"])
    }

    @Test func aMissingWorkflowMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epicWorkflow.get()
        }
    }

    // MARK: - The states

    @Test func withNoShapeGivenAPageOfStatesIsSlimAsTheAPIDefinesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        let page = try await testClient(transport).epicWorkflow.states.list()

        let name: String = page.items[0].name
        #expect(name == "To Do")
        #expect(page.items.map(\.id.rawValue) == [7000, 7001])
        #expect(page.items.map(\.kind) == [.unstarted, .started])
        #expect(page.total == 3)
        #expect(page.nextCursor == "states-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epic-workflow/states",
            query: ["fields": slimStateFields])
    }

    @Test func aFullStateHoldsNonOptionalValuesAndLeavesTheFieldsParameterOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        let page = try await testClient(transport).epicWorkflow.states.list(.full)

        let position: Int = page.items[0].position
        #expect(position == 1)
        #expect(page.items[0].color == "#cccccc")
        #expect(page.items[1].color == nil)
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func aSlimStateFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"current_items":1,"total_items":1,"entities":[{"id":7000,"name":"To Do"}]}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epicWorkflow.states.list()
        }
    }

    @Test func aStateSelectionReadsOnlyWhatWasAskedFor() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"current_items":1,"total_items":1,"entities":[{"id":7000,"color":null}]}"#))

        let page = try await testClient(transport).epicWorkflow.states.list(.fields([.color]))

        #expect(page.items[0].color == nil)
        #expect(page.items[0].name == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,color"])
    }

    @Test func aStateSelectionFailsWhenARequestedFieldIsMissing() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"current_items":1,"total_items":1,"entities":[{"id":7000}]}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epicWorkflow.states.list(.fields([.name]))
        }
    }

    @Test func aStateModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        let page = try await testClient(transport).epicWorkflow.states.list(StatePosition.self)

        #expect(page.items.map(\.position) == [1, 2])
        expectRequest(transport.requests.first, query: ["fields": "id,position"])
    }

    @Test func theStatesRequestSendsItsOptions() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        _ = try await testClient(transport).epicWorkflow.states.list(limit: 10, order: .ascending(.position))

        expectRequest(
            transport.requests.first,
            query: ["limit": "10", "order_by": "position", "order_dir": "asc", "fields": slimStateFields]
        )
    }

    @Test func aNextPageOfStatesSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/states.first-page", in: .module))

        _ = try await testClient(transport).epicWorkflow.states.list(after: "states-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epic-workflow/states",
            query: ["cursor": "states-cursor-two", "fields": slimStateFields]
        )
    }

    @Test(arguments: [0, -1, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()
        let expected = ShortcutError.validation(
            fields: [.init(name: "limit", reason: "must be between 1 and 100")],
            response: nil
        )

        await #expect(throws: expected) {
            _ = try await testClient(transport).epicWorkflow.states.list(limit: limit)
        }
        await #expect(throws: expected) {
            for try await _ in testClient(transport).epicWorkflow.states.all(limit: limit) {}
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aStateTypeRoundTripsToTheStringItCameFrom() throws {
        let encoded = try JSONEncoder().encode(Epic.State.Kind.unknown("paused"))

        #expect(String(bytes: encoded, encoding: .utf8) == #""paused""#)
    }
}

private struct WorkflowDates: FieldsModel {
    static var fields: Fields<Epic.Workflow.Field> { [.updatedAt] }

    let id: Epic.Workflow.ID
    let updatedAt: Date

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Workflow.Field.self)

        id = try container.decode(Epic.Workflow.ID.self, forKey: .id)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
}

private struct StatePosition: FieldsModel {
    static var fields: Fields<Epic.State.Field> { [.position] }

    let id: Epic.State.ID
    let position: Int

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.State.Field.self)

        id = try container.decode(Epic.State.ID.self, forKey: .id)
        position = try container.decode(Int.self, forKey: .position)
    }
}
