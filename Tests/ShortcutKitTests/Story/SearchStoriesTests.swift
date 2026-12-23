import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SearchStoriesTests {
    private let adam = SearchSubject.member(mention: "adam")

    /// Spec: `GET /api/v4/{workspace-slug}/stories/search`, operation `searchStories`, which pages with
    /// `next_page_url` and takes `query`, `limit`, `cursor` and `fields`.
    /// Observed: Fixtures/stories/search.page-1, -2 and -3, written from the spec shape and not recorded.
    /// Discrepancy: `is:backlog` finds the stories in backlog-type states, and `is:overdue` includes done stories. Every other
    /// operator was validated against the live API.
    @Test func aFirstPageSendsTheQueryTheLimitAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        let page = try await testClient(transport).stories.search(
            .owner(adam), .progress(.started), limit: 25)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/search",
            query: ["query": "owner:adam is:started", "limit": "25", "fields": everyStoryField]
        )
        #expect(page.items.map(\.id.rawValue) == [6001])
        #expect(page.nextCursor == "cursor-two")
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-2", in: .module))

        let page = try await testClient(transport).stories.search(after: "cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/search",
            query: ["cursor": "cursor-two", "fields": everyStoryField]
        )
        #expect(page.items.map(\.id.rawValue) == [6002])
    }

    @Test func aThreePageSearchYieldsEveryMatchInOrder() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/search.page-1", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("stories/search.page-2", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try .fixture("stories/search.page-3", in: .module))

        var ids: [Int] = []
        for try await story in try testClient(transport).stories.all(matching: [.raw("label:launch")], limit: 1) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [6001, 6002, 6003])
        #expect(transport.requests.count == 3)
        expectRequest(
            transport.requests[0],
            query: ["query": "label:launch", "limit": "1", "fields": everyStoryField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyStoryField])
        expectRequest(transport.requests[2], query: ["cursor": "cursor-three", "fields": everyStoryField])
    }

    @Test func aModelOfYourOwnSelectsItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        let page = try await testClient(transport).stories.search([.owner(adam)], SearchedStory.self)

        expectRequest(transport.requests.first, query: ["query": "owner:adam", "fields": "id,name"])
        #expect(page.items.first?.name == "Story 6001")
    }

    @Test func filtersKeptInAnArrayAreSentAsWritten() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))
        let filters: [Story.SearchFilter] = [try .owner(adam), try .progress(.done)]

        _ = try await testClient(transport).stories.search(filters)

        expectRequest(
            transport.requests.first, query: ["query": "owner:adam is:done", "fields": everyStoryField])
    }

    @Test func aFilterCanBeNegatedAndNegatingItAgainGivesTheOriginalBack() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        _ = try await testClient(transport).stories.search(
            .not(.progress(.started)), .not(.not(.owner(adam))), .not(.raw("has:comment")))

        expectRequest(
            transport.requests.first,
            query: ["query": "-is:started owner:adam -has:comment", "fields": everyStoryField])
    }

    @Test func freeTextIsSentAsAQuotedPhraseSoItCannotAddAnOperator() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        _ = try await testClient(transport).stories.search(.text("welcome owner:bob"))

        expectRequest(
            transport.requests.first,
            query: ["query": "\"welcome owner:bob\"", "fields": everyStoryField])
    }

    @Test(arguments: [("", "must not be empty"), ("say \"hi\"", "must not contain a double quote")])
    func freeTextThatCannotBeSentThrowsBeforeAnythingIsSent(words: String, reason: String) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(fields: [.init(name: "text", reason: reason)], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.text(words))
        }

        #expect(transport.requests.isEmpty)
    }

    /// The SDK sends a raw filter as written and does not read it, so the one thing it checks is that it is not empty.
    @Test func aRawFilterIsSentAsWrittenNextToTypedFilters() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        _ = try await testClient(transport).stories.search(.owner(adam), .raw("label:\"in review\""))

        expectRequest(
            transport.requests.first,
            query: ["query": "owner:adam label:\"in review\"", "fields": everyStoryField])
    }

    @Test func theFilterListsTheOperatorsItAccepts() {
        #expect(
            Story.SearchFilter.fields == [
                .id, .storyType, .estimate, .state, .progress, .team, .label, .epic, .objective, .workflow,
                .iteration, .owner, .requester, .title, .description, .comment, .has, .pullRequest, .branch, .commit,
                .externalLink, .externalID, .skillSet, .productArea, .technicalArea, .priority, .severity,
                .created, .updated, .completed, .moved, .started, .due, .archived, .unestimated, .blocked,
                .blocker, .overdue,
            ])
    }

    @Test func aSearchWithNoFiltersThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "a search needs at least one filter")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search()
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: ["ada lovelace", "ada\tlovelace"])
    func anOwnerWithWhitespaceThrowsBeforeAnythingIsSent(mention: String) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "owner", reason: "must not contain whitespace")],
                response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.owner(SearchSubject.member(mention: mention)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyRawFilterThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "raw", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.progress(.started), .raw(""))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideTheRangeThrowsBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.owner(adam), limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aSequenceOfAnInvalidSearchThrowsWhenReadAndSendsNothing() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            for try await _ in testClient(transport).stories.all(matching: []) {}
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [
        StoryFilterCase({ try .progress(.started) }, "is:started"),
        StoryFilterCase({ try .progress(.unstarted) }, "is:unstarted"),
        StoryFilterCase({ try .progress(.done) }, "is:done"),
        StoryFilterCase({ try .owner(SearchSubject.member(mention: "adam")) }, "owner:adam"),
        StoryFilterCase({ try .completed(.from(CalendarDay(year: 2026, month: 1, day: 5))) }, "completed:2026-01-05..*"),
        StoryFilterCase({ try .completed(.through(CalendarDay(year: 2026, month: 12, day: 31))) }, "completed:*..2026-12-31"),
        StoryFilterCase(
            { try .completed(.between(CalendarDay(year: 2026, month: 1, day: 5), CalendarDay(year: 2026, month: 2, day: 1))) },
            "completed:2026-01-05..2026-02-01"
        ),
    ])
    func eachFilterRendersItsOperator(row: StoryFilterCase) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/search.page-1", in: .module))

        _ = try await testClient(transport).stories.search(try row.filter())

        expectRequest(transport.requests.first, query: ["query": row.expected, "fields": everyStoryField])
    }

    /// A member's stories are found with `owner:<mention> is:started`, `is:unstarted` and `completed:<day>..*`,
    /// with the day read in UTC and a card's fields selected. The same searches are built here.
    @Test func aMembersStartedUnstartedAndCompletedStoriesAreExpressibleWithTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))

        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try #require(TimeZone(identifier: "UTC"))
        let since = CalendarDay(Date(timeIntervalSince1970: 1_762_300_800), in: utc)  // 2025-11-05T00:00:00Z

        let started: [Story.SearchFilter] = [try .owner(adam), try .progress(.started)]
        let unstarted: [Story.SearchFilter] = [try .owner(adam), try .progress(.unstarted)]
        let completed: [Story.SearchFilter] = [try .owner(adam), try .completed(.from(since))]

        for search in [started, unstarted, completed] {
            _ = try await testClient(transport).stories.search(search, StoryCard.self, limit: 100)
        }

        let cardFields = "id,name,story_type,workflow_state,epic,deadline,estimate,custom_field_values,checklist_items,team,updated_at"
        let queries = ["owner:adam is:started", "owner:adam is:unstarted", "owner:adam completed:2025-11-05..*"]

        for (request, query) in zip(transport.requests, queries) {
            expectRequest(
                request, path: "/api/v4/acme/stories/search",
                query: ["query": query, "limit": "100", "fields": cardFields])
        }
    }

    @Test func theSameInstantIsOnDifferentDaysInDifferentTimeZones() throws {
        let instant = Date(timeIntervalSince1970: 1_767_225_600 + 23 * 3600)  // 2026-01-01 23:00 UTC

        var london = Calendar(identifier: .gregorian)
        london.timeZone = try #require(TimeZone(identifier: "Europe/London"))

        var tokyo = Calendar(identifier: .gregorian)
        tokyo.timeZone = try #require(TimeZone(identifier: "Asia/Tokyo"))

        #expect(CalendarDay(instant, in: london).description == "2026-01-01")
        #expect(CalendarDay(instant, in: tokyo).description == "2026-01-02")
    }
}

@Entity(Story.Field.self)
private struct SearchedStory {
    let id: Story.ID
    let name: String
}

@Entity(Story.Field.self)
private struct StoryCard {
    let id: Story.ID
    let name: String
    let storyType: Story.Kind
    let workflowState: WorkflowState.Slim
    let epic: Epic.Slim?
    let deadline: Date?
    let estimate: Int?
    let customFieldValues: EmbeddedList<CustomFieldValue.Slim>
    let checklistItems: EmbeddedList<ChecklistItem.Slim>
    let team: Team.Slim?
    let updatedAt: Date
}
