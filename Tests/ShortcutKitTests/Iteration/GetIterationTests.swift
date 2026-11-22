import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct GetIterationTests {
    private let id = Iteration.ID(701)

    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}`, operation `getIteration`, answers
    /// `{"entity": {...}}`.
    /// Observed: Fixtures/iterations/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. The format of `start_date` and `end_date` is unconfirmed.
    @Test func aFullIterationDecodesEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("iterations/entity.all-fields", in: .module))

        let iteration = try await testClient(transport).iterations(id).get(.full)

        expectRequest(
            transport.requests.first, path: "/api/v4/acme/iterations/701", query: ["fields": everyIterationField])
        #expect(iteration.id == id)
        #expect(iteration.name == "Sprint 12")
        #expect(iteration.description == "Two weeks of onboarding work.")
        #expect(iteration.startDate == "2026-11-02")
        #expect(iteration.endDate == "2026-11-15")
        #expect(iteration.stories.total == 12)
        #expect(iteration.stories.items.first?.name == "Draft the welcome email")
        #expect(iteration.teams.items.first?.name == "Growth")
        #expect(iteration.followers.total == 3)
        #expect(iteration.labels.items.first?.name == "onboarding")
        #expect(iteration.mentionedMembers.items.isEmpty)
    }

    @Test func withNoShapeGivenItAsksForAFullIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module))

        let iteration = try await testClient(transport).iterations(id).get()

        expectRequest(
            transport.requests.first, path: "/api/v4/acme/iterations/701", query: ["fields": everyIterationField])
        #expect(iteration.appURL.absoluteString == "https://app.shortcut.com/acme/iteration/701")
    }

    @Test func aModelOfYourOwnSelectsItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module))

        let iteration = try await testClient(transport).iterations(id).get(IterationDates.self)

        expectRequest(transport.requests.first, query: ["fields": "id,start_date,end_date"])
        #expect(iteration.startDate == "2026-11-02")
    }

    @Test func aNullDescriptionReadsAsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":702,"description":null}}"#))

        let iteration = try await testClient(transport).iterations(Iteration.ID(702)).get(IterationNote.self)

        #expect(iteration.description == nil)
    }

    @Test func aFullIterationThatLeavesOutAFieldFailsAndNamesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":701,"name":"Sprint 12"}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).iterations(id).get(.full)
        }

        guard case .decoding(let location)? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }

        #expect(location.contains("description") || location.contains("start_date") || location.contains("app_url"))
    }

    @Test func aMissingIterationMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/iterations/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).iterations(Iteration.ID(999)).get()
        }
    }
}

@Entity(Iteration.Field.self)
private struct IterationDates {
    let id: Iteration.ID
    let startDate: String
    let endDate: String
}

@Entity(Iteration.Field.self)
private struct IterationNote {
    let id: Iteration.ID
    let description: String?
}
