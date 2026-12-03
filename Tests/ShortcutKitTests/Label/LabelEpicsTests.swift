import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct LabelEpicsTests {
    private let label = Label.ID(62)
    private let path = "/api/v4/acme/labels/62/epics"

    /// Spec: `GET /api/v4/{workspace-slug}/labels/{label-public-id}/epics` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of
    /// `Epic`.
    /// Observed: Fixtures/labels/epics.list.json, redacted from a live response. The page holds the epics that have the
    /// label. `order_by` of `position` or `created_at` answers 400, and a cursor with any other parameter but
    /// `fields` answers 422.
    /// Discrepancy: none. Validated against the live API.
    @Test func theListIsFullByDefaultAndAsksForTheLabelsEpics() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/epics.list", in: .module))

        let page = try await testClient(transport).labels(label).epics.list()

        #expect(page.items.map(\.id.rawValue) == [769])
        #expect(page.items.map(\.name) == ["Launch the new onboarding"])
        #expect(page.total == 1)
        #expect(page.nextCursor == nil)
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": everyEpicField])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/epics.list", in: .module))

        _ = try await testClient(transport).labels(label).epics.list(
            limit: 5, order: .ascending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "asc", "filter": "include_archived",
                "fields": everyEpicField,
            ]
        )
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/epics.list", in: .module))

        let page = try await testClient(transport).labels(label).epics.list(LabelEpicName.self)

        #expect(page.items.map(\.name) == ["Launch the new onboarding"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/epics.list", in: .module))

        _ = try await testClient(transport).labels(label).epics.list(after: "label-epics-two")

        expectRequest(
            transport.requests.first, path: path, query: ["cursor": "label-epics-two", "fields": everyEpicField])
    }

    @Test func allReadsThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/epics.list", in: .module))

        var ids: [Int] = []
        for try await epic in testClient(transport).labels(label).epics.all() {
            ids.append(epic.id.rawValue)
        }

        #expect(ids == [769])
        #expect(transport.requests.count == 1)
    }

    @Test func aMissingLabelMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/labels/999/epics", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).labels(Label.ID(999)).epics.list()
        }
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).labels(label).epics.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }
}

/// A model of the tests' own: just an epic's name.
@Entity(Epic.Field.self)
private struct LabelEpicName {
    let id: Epic.ID
    let name: String
}
