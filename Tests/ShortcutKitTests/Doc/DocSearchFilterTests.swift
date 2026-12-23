import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DocSearchFilterTests {
    private let fullFields =
        "id,title,archived,creator,content_html,"
        + "content_markdown,created_at,updated_at,uri,collections,followers"

    /// Spec: `/documents/search` takes the flags as parameters, and a flag sent as `false` finds the docs it is not.
    /// Observed against the sandbox: `created_by_me=true` found 8 of 20 docs and `false` the other 12, and a `-word` in
    /// the query was read as the word, not as an exclusion.
    /// Discrepancy: the API ignores the minus sign of a word, so a negated word is rejected before it is sent.
    @Test func filtersSendTheFlagsAsParametersAndANegatedFlagAsFalse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.search(
            .words("run book"), .text("on call"), .archived, .not(.createdByMe), .followedByMe, limit: 5)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/documents/search",
            query: [
                "query": "run book \"on call\"", "limit": "5", "archived": "true", "created_by_me": "false",
                "followed_by_me": "true", "fields": fullFields,
            ]
        )
    }

    @Test func aFlagIsLeftOutWhenNoFilterNamesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.search([.words("runbook"), .archived, .archived])

        expectRequest(
            transport.requests.first,
            query: ["query": "runbook", "archived": "true", "fields": fullFields]
        )
    }

    @Test func filtersCanBeWalkedAPageAtATime() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("docs/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=doc-cursor-two") == true }),
            reply: .json(Self.emptyPage))

        var titles: [String?] = []
        for try await doc in try testClient(transport).docs.all(matching: [.words("run"), .not(.archived)]) {
            titles.append(doc.title)
        }

        #expect(titles == ["Runbook", "Notes"])
        expectRequest(
            transport.requests[0], query: ["query": "run", "archived": "false", "fields": fullFields])
    }

    @Test func negatingAFlagTwiceSendsItAsAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.search(.words("runbook"), .not(.not(.createdByMe)))

        expectRequest(
            transport.requests.first,
            query: ["query": "runbook", "created_by_me": "true", "fields": fullFields]
        )
    }

    @Test func aFlagIsNotATermOfTheQuery() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "raw", reason: "is:created-by-me is not a filter of this search")],
                response: nil)
        ) {
            _ = try await testClient(transport).docs.search(.words("runbook"), .raw("is:created-by-me"))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aSearchThatCannotBeSentIsRejectedBeforeAnythingIsSent() async throws {
        let cases: [(() throws -> [Doc.SearchFilter], ShortcutError.Field)] = [
            ({ [.archived] }, .init(name: "query", reason: "must not be empty")),
            (
                { [try .words("run"), .not(try .words("old"))] },
                .init(name: "query[1]", reason: "a word cannot be excluded: the API ignores the minus sign")
            ),
            (
                { [try .words("run"), .archived, .not(.archived)] },
                .init(name: "archived", reason: "is both asked for and excluded")
            ),
            (
                { [try .words("run"), try .raw("owner:adam")] },
                .init(name: "raw", reason: "owner: is not an operator of this search")
            ),
            ({ [try .text(" ")] }, .init(name: "text", reason: "must not be empty")),
        ]

        for (filters, field) in cases {
            let transport = MockTransport()

            await #expect(throws: ShortcutError.validation(fields: [field], response: nil)) {
                _ = try await testClient(transport).docs.search(try filters())
            }

            #expect(transport.requests.isEmpty)
        }
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}
