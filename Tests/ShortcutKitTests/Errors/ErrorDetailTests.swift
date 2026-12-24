import Foundation
import ShortcutKit
import Testing

/// The rejected fields and the restriction an API error body can carry.
@Suite struct ErrorDetailTests {
    /// Observed: live 400 from `GET /stories?limit=-1`, and `?order_by=bogus`, on 2026-12-09.
    @Test func aRejectedFieldIsNamedWithWhatWasExpectedOfIt() async throws {
        let body = #"{"message":"The request included invalid or missing parameters.","errors":{"limit":["not",["An integer between 1 and 100",-1]]}}"#

        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "limit", reason: "An integer between 1 and 100")])
    }

    @Test func aFieldThatMustBeOneOfSeveralValuesListsThem() async throws {
        let body = #"{"errors":{"order_by":["not",[["updated_at","position","created_at"],"bogus"]]}}"#

        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "order_by", reason: "must be one of updated_at, position, created_at")])
    }

    @Test func theValueThatWasSentIsNeverInAReason() async throws {
        let body = #"{"errors":{"name":["not",["A string",{"secret":"hunter2"}]]}}"#

        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 422, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "name", reason: "A string")])
    }

    @Test func aFieldWithAShapeThatIsNotRecognisedIsStillNamed() async throws {
        let body = #"{"errors":{"b":["missing-key"],"a":{"nested":1}}}"#

        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "a", reason: nil), .init(name: "b", reason: nil)])
    }

    @Test(arguments: [#"{"message":"No"}"#, #"{"errors":{}}"#, #"{"errors":"nope"}"#, "not json", ""])
    func aBodyWithNoFieldsLeavesThemUnknown(body: String) async throws {
        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == nil)
    }

    @Test func aTokenInAReasonIsRedacted() async throws {
        let body = #"{"errors":{"name":["not",["Bearer \#(ErrorHarness.token)",1]]}}"#

        guard case .validation(let fields, _) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "name", reason: "Bearer [redacted]")])
    }

    /// Observed: live 403 from `GET /documents` in a workspace with docs switched off, on 2026-12-09.
    @Test func aDisabledFeatureIsForbiddenWithItsTag() async throws {
        let body = #"{"feature_tag":"docs","message":"The docs feature is not enabled for this workspace."}"#

        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 403, body: body))
                == .forbidden(
                    .init(
                        method: "GET", path: "/api/v4/acme/resource", status: 403,
                        message: "The docs feature is not enabled for this workspace.",
                        restriction: .featureDisabled(tag: "docs"))))
    }

    /// Observed: none. The body is the spec's `UnusableEntitlementError`, and no live call has returned one.
    @Test func anEntitlementViolationIsForbiddenWithItsTag() async throws {
        let body = #"{"reason_tag":"entitlement-violation","entitlement_tag":"max-teams","message":"Upgrade to add teams."}"#

        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 403, body: body))
                == .forbidden(
                    .init(
                        method: "GET", path: "/api/v4/acme/resource", status: 403,
                        message: "Upgrade to add teams.", restriction: .entitlement(tag: "max-teams"))))
    }

    @Test(arguments: [
        #"{"feature_tag":""}"#, #"{"feature_tag":7}"#, #"{"message":"No"}"#, "",
        #"{"entitlement_tag":"max-teams"}"#,
        #"{"reason_tag":"something-else","entitlement_tag":"max-teams"}"#,
        #"{"reason_tag":"entitlement-violation","entitlement_tag":""}"#,
        #"{"reason_tag":"entitlement-violation","entitlement_tag":"\#(String(repeating: "x", count: 64))"}"#,
    ])
    func aForbiddenBodyWithoutAUsableTagHasNoRestriction(body: String) async throws {
        guard case .forbidden(let response) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 403, body: body)) else {
            Issue.record("Expected forbidden")
            return
        }

        #expect(response.restriction == nil)
    }

    @Test func aTagOnAnotherStatusIsNotARestriction() async throws {
        let body = #"{"feature_tag":"docs"}"#

        guard case .notFound(let response) = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 404, body: body)) else {
            Issue.record("Expected notFound")
            return
        }

        #expect(response.restriction == nil)
    }

    @Test func aMessageAtTheSpecLimitIsKeptWhole() async throws {
        let message = String(String(repeating: "word ", count: 52).prefix(256))
        let client = ErrorHarness.client(statusCode: 403, body: #"{"message":"\#(message)"}"#)

        #expect(try await ErrorHarness.failure(of: client) == .forbidden(ErrorHarness.response(status: 403, message: message)))
    }

    @Test func aLongerMessageIsCutAndMarked() async throws {
        let client = ErrorHarness.client(statusCode: 500, body: #"{"message":"\#(String(repeating: "word ", count: 60))"}"#)

        guard case .server(let response) = try await ErrorHarness.failure(of: client) else {
            Issue.record("Expected server")
            return
        }

        #expect(response.message == String(String(repeating: "word ", count: 60).prefix(256)) + "…")
    }

    @Test(arguments: [
        "internal stack trace at line 42",
        #"{"error":"no message here"}"#,
        #"{"message":42}"#,
        #"{"message":"   "}"#,
        #"["message"]"#,
    ])
    func aBodyWithoutAUsableMessageGivesNoText(body: String) async throws {
        let client = ErrorHarness.client(statusCode: 500, body: body)

        guard case .server(let response) = try await ErrorHarness.failure(of: client) else {
            Issue.record("Expected server")
            return
        }

        #expect(response.message == nil)
    }
}
