import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkMembersTests {
    private let grace = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0002")!)
    private let ada = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0004")!)

    /// Spec: `PATCH /api/v4/{workspace-slug}/members/bulk` takes `{"members": [...]}` with 1 to 100 items, each an `id`
    /// and the fields of a single update (`disabled`, and `role` of `member`, `observer` or `admin`). It takes `limit`
    /// (1 to 100), `order_by` (`name`), `order_dir`, `filter` (`exclude_disabled` or `include_disabled`) and `fields`,
    /// and answers 200 with a page of the updated members. There is no bulk create or delete.
    /// Observed: Fixtures/members/bulk-updated.json, bulk-disabled.json and bulk-left-off.json, redacted from live
    /// responses. The page leaves out a member who is disabled, or who was already disabled, unless
    /// `filter=include_disabled` is sent, so the SDK sends it only when asked to. An id that is not a member answers 422
    /// and applies none of the updates, a role of `owner` or any other answers 400 for the whole request, and the same
    /// id twice is accepted, with the last update winning. A role the member already has answers 200, where a single
    /// update answers 422. Disabling a member takes them out of their teams, and enabling them again does not put them
    /// back.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-updated", in: .module))

        let page = try await testClient(transport).members.update([
            .init(id: grace, fields: .init(role: .set(.observer))),
            .init(id: ada, fields: .init(role: .set(.admin))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/members/bulk",
            query: ["limit": "2", "fields": everyMemberField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"members":[{"id":"00000000-0000-4000-8000-0000000f0002","role":"observer"},\
                {"id":"00000000-0000-4000-8000-0000000f0004","role":"admin"}]}
                """
        )
        #expect(page.items.map(\.name) == ["Grace Example", "Ada Example"])
        #expect(page.items.map(\.role) == [.observer, .admin])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aDisabledMemberIsOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-disabled", in: .module))

        let page = try await testClient(transport).members.update(
            [.init(id: grace, fields: .init(disabled: .set(true)))], disabled: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_disabled", "fields": everyMemberField],
            json: #"{"members":[{"disabled":true,"id":"00000000-0000-4000-8000-0000000f0002"}]}"#
        )
        #expect(page.items.map(\.disabled) == [true])
        #expect(page.items[0].teams.items.isEmpty)
    }

    @Test func aMemberWhoIsDisabledIsLeftOffThePageByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-left-off", in: .module))

        let page = try await testClient(transport).members.update([
            .init(id: grace, fields: .init(disabled: .set(true))),
            .init(id: ada, fields: .init(role: .set(.admin))),
        ])

        expectRequest(
            transport.requests.first,
            query: ["limit": "2", "fields": everyMemberField],
            json: """
                {"members":[{"disabled":true,"id":"00000000-0000-4000-8000-0000000f0002"},\
                {"id":"00000000-0000-4000-8000-0000000f0004","role":"admin"}]}
                """
        )
        #expect(page.items.map(\.name) == ["Ada Example"])
        #expect(page.items.map(\.disabled) == [false])
        #expect(page.total == 1)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-updated", in: .module))

        _ = try await testClient(transport).members.update([.init(id: grace, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"members":[{"id":"00000000-0000-4000-8000-0000000f0002"}]}"#)
    }

    @Test func updatedMembersCanBeReadAsAModelOfYourOwn() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-updated", in: .module))

        let page = try await testClient(transport).members.update(
            [.init(id: grace, fields: .init(role: .set(.observer)))], MemberSummary.self)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "1",
                "fields": "id,name,mention_name,email_address,role,disabled",
            ])
        #expect(page.items.map(\.name) == ["Grace Example", "Ada Example"])
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { _ in Member.BulkUpdate(id: grace, fields: .init()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "members", reason: "must be 1 to 100 members")], response: nil)
        ) {
            _ = try await testClient(transport).members.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aHundredUpdatesAreSentWithAPageOfAHundred() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/bulk-updated", in: .module))

        _ = try await testClient(transport).members.update(
            (0..<100).map { _ in Member.BulkUpdate(id: grace, fields: .init()) })

        expectRequest(transport.requests.first, query: ["limit": "100", "fields": everyMemberField])
    }

    @Test func aRoleTheAPIDoesNotAcceptIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "members[1].role", reason: "must be admin, member or observer")], response: nil)
        ) {
            _ = try await testClient(transport).members.update([
                .init(id: grace, fields: .init(role: .set(.member))),
                .init(id: ada, fields: .init(role: .set(.owner))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAMemberMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"Invalid param: id=|00000000-0000-4000-8000-000000000001|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/members/bulk", status: 422,
                    message: "Invalid param: id=|00000000-0000-4000-8000-000000000001|"))
        ) {
            _ = try await testClient(transport).members.update([.init(id: grace, fields: .init())])
        }
    }

    @Test func aCallerWhoIsNotAnAdminMapsToForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 403))

        await #expect(
            throws: ShortcutError.forbidden(
                .init(method: "PATCH", path: "/api/v4/acme/members/bulk", status: 403, message: nil))
        ) {
            _ = try await testClient(transport).members.update([.init(id: grace, fields: .init())])
        }
    }
}
