import Foundation
import ShortcutKit
import Testing

/// What the observer is told when a requested field of an epic or a member is not what the API should send.
@Suite struct FieldReportTests {
    private let epic = Epic.ID(101)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    private struct Report: Equatable {
        let keyPath: String
        let reason: Observer.DropReason
    }

    // MARK: - A complete response

    /// Spec: `Epic` marks `completed_at`, `completed_at_override`, `deadline`, `external_id`, `planned_start_date`,
    /// `requester`, `started_at` and `started_at_override` nullable.
    /// Observed: all 59 epics of a live workspace had every field, and those that are null were null.
    /// Discrepancy: the fixture is written from the spec shape and not recorded.
    @Test func aCompleteEpicIsNotReportedEvenWhereAFieldIsNull() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let epic = try await client(transport, events).epics(epic).get(.fields(.all))

        #expect(epic.deadline == nil)
        #expect(epic.requester == nil)
        #expect(reports(events).isEmpty)
    }

    @Test func aMemberWithNoEmailIsNotReported() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("members/entity.all-fields") { $0["email_address"] = NSNull() })

        let result = try await client(transport, events).members(member).get(.fields(.all))

        #expect(result.emailAddress == nil)
        #expect(reports(events).isEmpty)
    }

    // MARK: - A field that is missing

    @Test func aRequestedFieldThatIsMissingIsReportedAndNothingElseIs() async throws {
        let events = ObservedEvents()
        let capture = DropCapture()
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        let result = try await capture.runAsync {
            try await client(transport, events).epics(epic).get(.fields([.name, .deadline, .description]))
        }

        #expect(result.name == "Only a name")
        #expect(
            reports(events) == [
                Report(keyPath: "entity.description", reason: .missing),
                Report(keyPath: "entity.deadline", reason: .missing),
            ])
        #expect(capture.traps.isEmpty, "A missing field is reported to the observer and does not stop a Debug build.")
    }

    @Test func askingForEveryFieldMeansAMissingOneIsReported() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        _ = try await client(transport, events).epics(epic).get(.fields(.all))

        let names = Set(reports(events).map(\.keyPath))

        #expect(names.count == Epic.Field.allCases.count - 2)
        #expect(names.contains("entity.owners"))
        #expect(names.contains("entity.deadline"))
        #expect(names.contains("entity.name") == false)
    }

    @Test func aFieldThatWasNotRequestedIsNotReported() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"archived":false}}"#))

        _ = try await client(transport, events).epics(epic).get(.fields([.isArchived]))

        #expect(reports(events).isEmpty)
    }

    @Test func aMemberWithoutARequestedNameIsReported() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":"00000000-0000-4000-8000-000000000001"}}"#))

        let result = try await client(transport, events).members(member).get(.fields([.name]))

        #expect(result.name == nil)
        #expect(reports(events) == [Report(keyPath: "entity.name", reason: .missing)])
    }

    // MARK: - A field that is null

    @Test func aNullWhereTheSpecDoesNotAllowItIsReported() async throws {
        let events = ObservedEvents()
        let capture = DropCapture()
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("epics/entity.all-fields") { $0["name"] = NSNull() })

        let result = try await capture.runAsync { try await client(transport, events).epics(epic).get(.fields(.all)) }

        #expect(result.name == nil)
        #expect(reports(events) == [Report(keyPath: "entity.name", reason: .null)])
        #expect(capture.traps.isEmpty)
    }

    // MARK: - A field of the wrong type

    @Test func aValueOfTheWrongTypeIsReportedAndStopsADebugBuild() async throws {
        let events = ObservedEvents()
        let capture = DropCapture()
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("epics/entity.all-fields") { $0["name"] = 42 })

        let result = try await capture.runAsync { try await client(transport, events).epics(epic).get(.fields(.all)) }

        #expect(result.name == nil)
        #expect(reports(events) == [Report(keyPath: "entity.name", reason: .invalidType)])
        #expect(capture.traps.count == 1)
    }

    // MARK: - Pages and embedded entities

    @Test func everyItemOfAPageIsChecked() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))

        let page = try await client(transport, events).epics.list(.fields([.name, .deadline]))

        #expect(page.items.count == 2)
        #expect(
            reports(events) == [
                Report(keyPath: "entities[0].deadline", reason: .missing),
                Report(keyPath: "entities[1].deadline", reason: .missing),
            ])
    }

    @Test func anEmbeddedMemberWithoutANameDoesNotLoseTheListOrTheEpic() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: try edited("epics/entity.all-fields") { entity in
                var owners = entity["owners"] as? [String: Any] ?? [:]
                owners["entities"] = [["id": "00000000-0000-4000-8000-000000000001"]]
                entity["owners"] = owners
            })

        let result = try await client(transport, events).epics(epic).get(.fields(.all))

        #expect(result.owners?.items.count == 1)
        #expect(result.owners?.items.first?.name == nil)
        #expect(result.name == "Launch the new onboarding")
        #expect(reports(events).isEmpty)
    }

    @Test func anItemWithoutAnIDStillFailsThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.missing-id", in: .module))

        await #expect(throws: ShortcutError.self) {
            _ = try await client(transport, ObservedEvents()).epics.list(.fields(.all))
        }
    }

    // MARK: - Helpers

    private func client(_ transport: MockTransport, _ events: ObservedEvents) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "test-token", workspace: "acme"),
            configuration: Configuration(transport: transport, observer: events.observer)
        )
    }

    private func reports(_ events: ObservedEvents) -> [Report] {
        events.all.compactMap { event in
            guard case .fieldDropped(_, let keyPath, let reason) = event else {
                return nil
            }

            return Report(keyPath: keyPath, reason: reason)
        }
    }

    /// A fixture with its entity changed.
    private func edited(_ name: String, change: (inout [String: Any]) -> Void) throws -> MockTransport.Reply {
        let data = try Fixture.data(named: name, in: .module)
        var wrapper = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var entity = try #require(wrapper["entity"] as? [String: Any])

        change(&entity)
        wrapper["entity"] = entity

        let json = try #require(String(bytes: try JSONSerialization.data(withJSONObject: wrapper), encoding: .utf8))

        return .json(json)
    }
}
