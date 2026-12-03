import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateMemberTests {
    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0002")!)
    private let path = "/api/v4/acme/members/00000000-0000-4000-8000-0000000f0002"

    /// Spec: `PATCH /api/v4/{workspace-slug}/members/{member-public-id}` takes `disabled` and `role` (`member`,
    /// `observer`, `admin`), and `fields`. It answers `{"entity": Member}`, and 403 to a caller who is not an admin.
    /// Observed: Fixtures/members/updated.json, redacted from a live response. A role of `owner` or any other answers
    /// 400, a role the member already has answers 422 `Can not set role to existing setting for role.`, an empty body
    /// answers 200 and changes nothing, and an unknown member answers 404. Disabling a member takes them out of their
    /// teams, and enabling them again does not put them back.
    /// Discrepancy: none. Validated against the live API.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/updated", in: .module))

        let member = try await testClient(transport).members(id).update(with: .init(role: .set(.observer)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: path,
            query: ["fields": everyMemberField],
            headers: ["Content-Type": "application/json"],
            json: #"{"role":"observer"}"#
        )
        #expect(member.role == .observer)
        #expect(member.disabled == false)
        #expect(member.name == "Grace Example")
    }

    @Test func disablingAMemberSendsDisabled() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/updated", in: .module))

        _ = try await testClient(transport).members(id).update(with: .init(disabled: .set(true)))

        expectRequest(transport.requests.first, json: #"{"disabled":true}"#)
    }

    @Test func anUpdateWithNothingSetSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/updated", in: .module))

        _ = try await testClient(transport).members(id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/updated", in: .module))

        let member = try await testClient(transport).members(id).update(
            with: .init(role: .set(.member)), UpdatedMemberName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(member.name == "Grace Example")
    }

    @Test(arguments: [Member.Role.owner, .unknown("super")])
    func aRoleTheAPIDoesNotAcceptIsRejectedBeforeAnythingIsSent(role: Member.Role) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "role", reason: "must be admin, member or observer")], response: nil)
        ) {
            _ = try await testClient(transport).members(id).update(with: .init(role: .set(role)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRoleTheMemberAlreadyHasMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Can not set role to existing setting for role."}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: path, status: 422,
                    message: "Can not set role to existing setting for role."))
        ) {
            _ = try await testClient(transport).members(id).update(with: .init(role: .set(.admin)))
        }
    }

    @Test func aCallerWhoIsNotAnAdminMapsToForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 403))

        await #expect(
            throws: ShortcutError.forbidden(.init(method: "PATCH", path: path, status: 403, message: nil))
        ) {
            _ = try await testClient(transport).members(id).update(with: .init(disabled: .set(true)))
        }
    }

    @Test func aMissingMemberMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(.init(method: "PATCH", path: path, status: 404, message: nil))
        ) {
            _ = try await testClient(transport).members(id).update(with: .init(disabled: .set(true)))
        }
    }
}

/// A model of the tests' own: just a member's name.
@Entity(Member.Field.self)
private struct UpdatedMemberName {
    let id: Member.ID
    let name: String
}
