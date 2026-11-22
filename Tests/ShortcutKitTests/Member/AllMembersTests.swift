import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AllMembersTests {

    /// Spec: `GET /api/v4/{workspace-slug}/members` pages with `next_page_url`, which carries the cursor.
    /// Observed: Fixtures/members/list.first-page, list.second-page and list.third-page, written from the spec shape
    /// and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aThreePageListYieldsEveryMemberInOrder() async throws {
        let transport = threePageTransport()

        var names: [String] = []
        for try await member in testClient(transport).members.all() {
            names.append(member.name)
        }

        #expect(names == ["Ada Example", "Grace Example", "Katherine Example", "Margaret Example"])
        #expect(transport.requests.count == 3)
        expectRequest(transport.requests[0], path: "/api/v4/acme/members", query: ["fields": everyMemberField])
        expectRequest(transport.requests[1], query: ["cursor": "members-two", "fields": everyMemberField])
        expectRequest(transport.requests[2], query: ["cursor": "members-three", "fields": everyMemberField])
    }

    @Test func theOptionsGoOnTheFirstRequestOnlyAndTheLaterPagesCarryOnlyACursor() async throws {
        let transport = threePageTransport()
        let members = testClient(transport).members.all(MemberSummary.self, limit: 2, order: .descending(.name))

        for try await _ in members {}

        expectRequest(
            transport.requests[0],
            query: [
                "limit": "2", "order_by": "name", "order_dir": "desc",
                "fields": "id,name,mention_name,email_address,role,disabled",
            ]
        )
        expectRequest(
            transport.requests[1],
            query: ["cursor": "members-two", "fields": "id,name,mention_name,email_address,role,disabled"]
        )
    }

    @Test func aFailureOnTheSecondPageThrowsAndNoThirdRequestIsSent() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: .json(#"{"message":"down"}"#, status: 500))

        var count = 0

        await #expect(
            throws: ShortcutError.server(
                .init(method: "GET", path: "/api/v4/acme/members", status: 500, message: "down"))
        ) {
            for try await _ in testClient(transport).members.all() {
                count += 1
            }
        }

        #expect(count == 2)
        #expect(transport.requests.count == 2)
    }

    @Test func aLimitOutsideOneToAHundredThrowsWhenReadAndSendsNothing() async throws {
        let transport = threePageTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            for try await _ in testClient(transport).members.all(limit: 101) {}
        }

        #expect(transport.requests.isEmpty)
    }

    private func threePageTransport() -> MockTransport {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try! .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: try! .fixture("members/list.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-three") == true }),
            reply: try! .fixture("members/list.third-page", in: .module))
        return transport
    }
}
