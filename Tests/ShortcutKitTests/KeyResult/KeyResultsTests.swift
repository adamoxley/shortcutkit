import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct KeyResultsTests {
    private let fullFields =
        "id,name,type,progress,objective,initial_observed_value,current_observed_value,current_target_value,"
        + "created_at,updated_at,uri"
    private let id = KeyResult.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0002")!)
    private let path = "/api/v4/acme/key-results/00000000-0000-4000-8000-0000000f0002"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/key-results` takes `limit`, `cursor`, `order_by` (`updated_at`),
    /// `order_dir`, `filter` (`all`) and `fields`, and answers a page of `KeyResult`.
    /// Observed: Fixtures/key-results/list.json, redacted from a live response. A limit of 0 answers 400, `order_by` of
    /// `created_at` answers 400, and a cursor with any other parameter but `fields` answers 422.
    /// Discrepancy: none. Validated against the live API.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/list", in: .module))

        let page = try await testClient(transport).keyResults.list()

        #expect(page.items.map(\.name) == ["Improve onboarding completion rate"])
        #expect(page.items[0].type == .percent)
        #expect(page.items[0].progress == 30)
        #expect(page.total == 1)
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/key-results", query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/list", in: .module))

        _ = try await testClient(transport).keyResults.list(limit: 5, order: .ascending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "updated_at", "order_dir": "asc", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/list", in: .module))

        let page = try await testClient(transport).keyResults.list(KeyResultName.self)

        #expect(page.items.map(\.name) == ["Improve onboarding completion rate"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/list", in: .module))

        _ = try await testClient(transport).keyResults.list(after: "key-results-two")

        expectRequest(
            transport.requests.first, query: ["cursor": "key-results-two", "fields": fullFields])
    }

    @Test func allReadsThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/list", in: .module))

        var names: [String] = []
        for try await keyResult in testClient(transport).keyResults.all() {
            names.append(keyResult.name)
        }

        #expect(names == ["Improve onboarding completion rate"])
        #expect(transport.requests.count == 1)
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).keyResults.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/key-results/{key-result-public-id}` takes `fields` and answers
    /// `{"entity": KeyResult}`.
    /// Observed: Fixtures/key-results/entity.json, entity-percent.json, entity-numeric.json and entity-boolean.json,
    /// redacted from live responses, one for each type. A percent and a numeric key result both send `numeric_value` as
    /// a decimal string, and a boolean one sends `boolean_value`.
    /// Discrepancy: none. Validated against the live API.
    @Test func aKeyResultIsReadInFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/entity", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).get()

        #expect(keyResult.id == id)
        #expect(keyResult.objective.name == "Grow the business")
        guard case .percent(let measurement) = keyResult.measure else {
            Issue.record("Expected a percent key result")
            return
        }
        #expect(measurement.current.value == 3)
        #expect(measurement.target.value == 10)
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": fullFields])
    }

    @Test func aMissingKeyResultMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(.init(method: "GET", path: path, status: 404, message: nil))
        ) {
            _ = try await testClient(transport).keyResults(id).get()
        }
    }

    // MARK: - Update

    /// Spec: `PUT /api/v4/{workspace-slug}/key-results/{key-result-public-id}` takes `name` (up to 1,024 characters),
    /// `initial_observed_value`, `observed_value` and `target_value`, each a `boolean_value` or a `numeric_value` as a
    /// decimal string of at most two places, and `fields`. It answers `{"entity": KeyResult}`.
    /// Observed: Fixtures/key-results/updated.json, updated-percent.json, updated-numeric.json and updated-boolean.json,
    /// redacted from live responses, one for each type. A part of the body is enough, and an empty body answers 200.
    /// A percent and a numeric key result take decimals of up to two places, a negative number and a number over 100,
    /// and answer 422 `Invalid numeric value.` for three places. A boolean for a percent or numeric key result answers
    /// 422 `Invalid boolean value for numeric key result.`, a number for a boolean one answers 422 `Invalid numeric
    /// value for boolean key result.`, and an unknown key result answers 404.
    /// Discrepancy: none. Validated against the live API.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).update(
            with: .init(name: .set("Improve onboarding completion"), observedValue: .set(.numeric(5.5))))

        expectRequest(
            transport.requests.first,
            method: "PUT",
            path: path,
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Improve onboarding completion","observed_value":{"numeric_value":"5.5"}}"#
        )
        #expect(keyResult.name == "Improve onboarding completion")
    }

    @Test func everyValueIsSentUnderItsOwnName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated", in: .module))

        _ = try await testClient(transport).keyResults(id).update(
            with: .init(
                initialObservedValue: .set(.numeric(0)), observedValue: .set(.boolean(true)),
                targetValue: .set(.numeric(100))))

        expectRequest(
            transport.requests.first,
            json: """
                {"initial_observed_value":{"numeric_value":"0"},"observed_value":{"boolean_value":true},\
                "target_value":{"numeric_value":"100"}}
                """
        )
    }

    @Test func anUpdateWithNothingSetSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated", in: .module))

        _ = try await testClient(transport).keyResults(id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("key-results/updated", in: .module))

        let keyResult = try await testClient(transport).keyResults(id).update(
            with: .init(name: .set("Improve onboarding completion")), KeyResultName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(keyResult.name == "Improve onboarding completion")
    }

    @Test func aNameOrANumberOutsideTheLimitsIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be at most 1,024 characters"),
                    .init(name: "observed_value", reason: "must have at most two decimal places"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).keyResults(id).update(
                with: .init(
                    name: .set(String(repeating: "x", count: 1_025)),
                    observedValue: .set(.numeric(Decimal(string: "1.234")!))
                ))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aValueTheKeyResultDoesNotTakeMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid boolean value for numeric key result."}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PUT", path: path, status: 422,
                    message: "Invalid boolean value for numeric key result."))
        ) {
            _ = try await testClient(transport).keyResults(id).update(with: .init(observedValue: .set(.boolean(true))))
        }
    }

    @Test func aMissingKeyResultMapsToNotFoundOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(.init(method: "PUT", path: path, status: 404, message: nil))
        ) {
            _ = try await testClient(transport).keyResults(id).update(with: .init(name: .set("x")))
        }
    }
}

/// A model of the tests' own: just a key result's name.
@Entity(KeyResult.Field.self)
private struct KeyResultName {
    let id: KeyResult.ID
    let name: String
}
