import Foundation
import ShortcutKit
import Testing

/// How a selection reads the fields it asked for and the ones it did not.
@Suite struct SelectedFieldsTests {
    private let epic = Epic.ID(101)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    // MARK: - A field that was asked for

    /// Spec: `Epic` marks `completed_at`, `completed_at_override`, `deadline`, `external_id`, `planned_start_date`,
    /// `requester`, `started_at` and `started_at_override` nullable.
    /// Observed: all 59 epics of a live workspace had every field, and those that are null were null.
    /// Discrepancy: the fixture is written from the spec shape and not recorded.
    @Test func everyFieldAskedForIsReadAndANullableOneThatIsNullIsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let result = try await testClient(transport).epics(epic).get(.fields(.all))

        #expect(result.name == "Launch the new onboarding")
        #expect(result.deadline == nil)
        #expect(result.requester == nil)
    }

    @Test func aMemberWithNoEmailReadsTheEmailAsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("members/entity.all-fields") { $0["email_address"] = NSNull() })

        let result = try await testClient(transport).members(member).get(.fields(.all))

        #expect(result.emailAddress == nil)
        #expect(result.name == "Ada Example")
    }

    @Test func aNullableFieldThatIsMissingReadsAsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        let result = try await testClient(transport).epics(epic).get(.fields([.name, .deadline]))

        #expect(result.name == "Only a name")
        #expect(result.deadline == nil)
    }

    @Test func aFieldThatCannotBeNullAndIsMissingThrows() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).get(.fields([.name, .description]))
        }

        guard case .decoding(let location)? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }

        #expect(location.contains("description"))
    }

    @Test func aFieldThatCannotBeNullAndIsNullThrows() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("epics/entity.all-fields") { $0["name"] = NSNull() })

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).get(.fields(.all))
        }

        guard case .decoding(let location)? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }

        #expect(location.contains("name"))
    }

    @Test func aValueOfTheWrongTypeThrows() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try edited("epics/entity.all-fields") { $0["name"] = 42 })

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).get(.fields(.all))
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    // MARK: - A field that was not asked for

    @Test func aFieldThatWasNotAskedForReadsAsNilWhateverTheResponseHolds() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"archived":false}}"#))

        let result = try await testClient(transport).epics(epic).get(.fields([.isArchived]))

        #expect(result.isArchived == false)
        #expect(result.name == nil)
        #expect(result.deadline == nil)
    }

    // MARK: - Pages and ids

    @Test func oneItemOfAPageThatLacksARequestedFieldFailsThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics.list(.fields([.name, .mentionedTeams]))
        }
    }

    @Test func anItemWithoutAnIDStillFailsThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.missing-id", in: .module))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics.list(.fields([.name]))
        }
    }

    // MARK: - Helpers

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
