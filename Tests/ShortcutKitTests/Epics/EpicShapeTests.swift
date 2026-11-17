import Foundation
import ShortcutKit
import Testing

@Suite struct EpicShapeTests {
    private let id = Epic.ID(101)

    /// Spec: `EpicSlim` requires `app_url`, `entity_type`, `id`, `name` and `uri`.
    /// Observed: a live workspace returned every `Epic` property on all 59 of its epics.
    /// Discrepancy: the fixture is written from the spec shape and not recorded.
    @Test func withNoShapeGivenTheResultIsSlimAsTheAPIDefinesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let epic = try await testClient(transport).epics(id).get()

        let name: String = epic.name
        #expect(name == "Launch the new onboarding")
        #expect(epic.appURL.absoluteString == "https://app.shortcut.com/acme/epic/101")
        #expect(epic.uri.absoluteString == "https://api.app.shortcut.com/api/v4/acme/epics/101")
        expectRequest(transport.requests.first, query: ["fields": "id,name,app_url,uri"])
    }

    /// Spec: `Epic` declares no required fields, but all but eight are not nullable, and leaving `fields` out returns
    /// all of them.
    @Test func fullHoldsNonOptionalValuesAndLeavesTheFieldsParameterOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let epic = try await testClient(transport).epics(id).get(.full)

        let name: String = epic.name
        let description: String = epic.description
        let updatedAt: Date = epic.updatedAt
        let isArchived: Bool = epic.isArchived
        let owners = epic.owners.items

        #expect(name == "Launch the new onboarding")
        #expect(description.isEmpty == false)
        #expect(updatedAt.timeIntervalSince1970 > 0)
        #expect(isArchived == false)
        #expect(owners.first?.name == "Ada Example")
        #expect(epic.state.kind == .started)
        #expect(epic.deadline == nil)
        #expect(epic.requester == nil)
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func fullFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(id).get(.full)
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func fieldsAsksForOnlyThoseAndEveryPropertyButIDIsOptional() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"archived":false}}"#))

        let epic = try await testClient(transport).epics(id).get(.fields([.isArchived]))

        #expect(epic.isArchived == false)
        #expect(epic.name == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,archived"])
    }

    @Test func aPageOfSlimsPagesByCursorWithTheShapesFields() async throws {
        let transport = scriptedPages()

        let client = testClient(transport)
        let first = try await client.epics.list(limit: 2)
        let second = try await client.epics.list(after: try #require(first.nextCursor))

        #expect(first.items.map(\.name) == ["Launch the new onboarding", "Tidy the backlog"])
        #expect(second.items.map(\.id.rawValue) == [103])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": "id,name,app_url,uri"])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": "id,name,app_url,uri"])
    }

    @Test func aFullPageFailsAsAWholeWhenAnEpicLeavesOutAField() async throws {
        let transport = scriptedPages()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics.list(.full)
        }
    }

    @Test func aConsumersOwnModelDeclaresItsFieldsAndGetDecodesIntoIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let epic = try await testClient(transport).epics(id).get(NameAndDeadline.self)

        #expect(epic.name == "Launch the new onboarding")
        #expect(epic.deadline == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,name,deadline"])
    }

    @Test func aConsumersOwnModelWorksForListAndNextPageWithSortingAndLimit() async throws {
        let transport = scriptedPages()
        let epics = testClient(transport).epics

        let first = try await epics.list(NameAndDeadline.self, limit: 2, order: .descending(.updatedAt))
        let second = try await epics.list(after: try #require(first.nextCursor), NameAndDeadline.self)

        #expect(first.items.map(\.name) == ["Launch the new onboarding", "Tidy the backlog"])
        #expect(second.items.map(\.id.rawValue) == [103])
        expectRequest(
            transport.requests[0],
            query: ["limit": "2", "order_by": "updated_at", "order_dir": "desc", "fields": "id,name,deadline"])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": "id,name,deadline"])
    }

    @Test func aConsumersOwnModelWorksForAll() async throws {
        let transport = scriptedPages()

        var ids: [Int] = []
        for try await epic in testClient(transport).epics.all(NameAndDeadline.self, archived: .include) {
            ids.append(epic.id.rawValue)
        }

        #expect(ids == [101, 102, 103, 104])
        expectRequest(transport.requests[0], query: ["filter": "include_archived", "fields": "id,name,deadline"])
    }

    @Test func updateReturnsTheShapeAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))
        let epics = testClient(transport).epics
        let update = Epic.Update(name: .set("Renamed"))

        let slim = try await epics(id).update(with: update)
        let full = try await epics(id).update(with: update, .full)
        let selection = try await epics(id).update(with: update, .fields([.name]))
        let mine = try await epics(id).update(with: update, NameAndDeadline.self)

        #expect(slim.name == "Launch the new onboarding")
        #expect(full.isStarted == true)
        #expect(selection.name == "Launch the new onboarding")
        #expect(mine.name == "Launch the new onboarding")
        expectRequest(transport.requests[0], query: ["fields": "id,name,app_url,uri"])
        expectRequest(transport.requests[1], query: [:])
        expectRequest(transport.requests[2], query: ["fields": "id,name"])
        expectRequest(transport.requests[3], query: ["fields": "id,name,deadline"])
    }

    @Test func theResultOfEveryShapeHasAnEpicID() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))
        let epics = testClient(transport).epics

        let ids: [Epic.ID] = [
            try await epics(id).get().id,
            try await epics(id).get(.full).id,
            try await epics(id).get(.fields([.name])).id,
            try await epics(id).get(NameAndDeadline.self).id,
        ]

        #expect(ids == Array(repeating: id, count: 4))
    }

    @Test func theBuiltInModelsDeclareTheirFields() {
        #expect(Epic.Slim.fields.names == ["id", "name", "app_url", "uri"])
        #expect(Epic.Full.fields.names == nil)
    }

    private func scriptedPages() -> MockTransport {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try! .fixture("epics/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try! .fixture("epics/all.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try! .fixture("epics/all.third-page", in: .module))
        return transport
    }
}

/// A model a consumer defines for itself: it declares its fields and decodes them with the SDK's field enum.
private struct NameAndDeadline: FieldsModel {
    static var fields: Fields<Epic.Field> { [.name, .deadline] }

    let id: Epic.ID
    let name: String
    let deadline: Date?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Field.self)

        id = try container.decode(Epic.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        deadline = try container.decodeIfPresent(Date.self, forKey: .deadline)
    }
}
