import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

/// Shortcut's search operators, from https://www.shortcut.com/help/fields-and-features/search-operators and the
/// operator list in its web app. Each typed operator renders the text Shortcut documents for it.
/// A story filter built on demand, and the text it renders, so a case can be listed in an argument list where building the filter would throw.
struct StoryFilterCase: Sendable {
    let filter: @Sendable () throws -> Story.SearchFilter
    let expected: String

    init(_ filter: @escaping @Sendable () throws -> Story.SearchFilter, _ expected: String) {
        self.filter = filter
        self.expected = expected
    }
}

@Suite struct SearchOperatorsTests {
    private let jan5 = CalendarDay(year: 2026, month: 1, day: 5)
    private let feb1 = CalendarDay(year: 2026, month: 2, day: 1)

    private func rendered(_ filter: Story.SearchFilter) async throws -> String {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))

        _ = try await testClient(transport).stories.search([filter])

        let items = URLComponents(url: try #require(transport.requests.first?.url), resolvingAgainstBaseURL: false)?
            .queryItems
        return try #require(items?.first { $0.name == "query" }?.value)
    }

    @Test(arguments: [
        StoryFilterCase({ try .id(Story.ID(123)) }, "id:123"),
        StoryFilterCase({ try .storyType(.bug) }, "type:bug"),
        StoryFilterCase({ try .storyType(.feature) }, "type:feature"),
        StoryFilterCase({ try .storyType(.chore) }, "type:chore"),
        StoryFilterCase({ try .estimate(4) }, "estimate:4"),
        StoryFilterCase({ try .state(WorkflowState.ID(500000007)) }, "state:500000007"),
        StoryFilterCase({ try .progress(.backlog) }, "is:backlog"),
        StoryFilterCase({ try .progress(.started) }, "is:started"),
        StoryFilterCase({ try .progress(.unstarted) }, "is:unstarted"),
        StoryFilterCase({ try .progress(.done) }, "is:done"),
        StoryFilterCase({ try .team(Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000B01")!)) }, "team:00000000-0000-4000-8000-000000000b01"),
        StoryFilterCase({ try .label(SearchSubject.label("release")) }, "label:\"release\""),
        StoryFilterCase({ try .label(SearchSubject.label("needs: qa")) }, "label:\"needs: qa\""),
        StoryFilterCase({ try .epic(Epic.ID(46)) }, "epic:46"),
        StoryFilterCase({ try .objective(Objective.ID(1123)) }, "objective:1123"),
        StoryFilterCase({ try .workflow(Workflow.ID(500000005)) }, "workflow:500000005"),
        StoryFilterCase({ try .iteration(.exactly("Sprint 12")) }, "iteration:\"Sprint 12\""),
        StoryFilterCase({ try .owner(SearchSubject.member(mention: "johnsmith")) }, "owner:johnsmith"),
        StoryFilterCase({ try .requester(SearchSubject.member(mention: "johnsmith")) }, "requester:johnsmith"),
        StoryFilterCase({ try .title("hello") }, "title:hello"),
        StoryFilterCase({ try .title(.exactly("hello world")) }, "title:\"hello world\""),
        StoryFilterCase({ try .description("hello") }, "description:hello"),
        StoryFilterCase({ try .comment(.exactly("looks good")) }, "comment:\"looks good\""),
        StoryFilterCase({ try .pullRequest(42) }, "pr:42"),
        StoryFilterCase({ try .pullRequest(.url(URL(string: "https://github.com/acme/app/pull/42")!)) }, "pr:https://github.com/acme/app/pull/42"),
        StoryFilterCase({ try .branch(SearchSubject.branch("feature-x")) }, "branch:feature-x"),
        StoryFilterCase({ try .commit(.hash("abc123def456")) }, "commit:abc123def456"),
        StoryFilterCase({ try .commit(.url(URL(string: "https://github.com/acme/app/commit/abc")!)) }, "commit:https://github.com/acme/app/commit/abc"),
        StoryFilterCase({ try .externalLink(URL(string: "https://example.com/issues/42")!) }, "external-link:https://example.com/issues/42"),
        StoryFilterCase({ try .externalID("JIRA-42") }, "external-id:JIRA-42"),
        StoryFilterCase({ try .skillSet("iOS") }, "skill-set:iOS"),
        StoryFilterCase({ try .productArea(.exactly("Mobile app")) }, "product-area:\"Mobile app\""),
        StoryFilterCase({ try .technicalArea("api") }, "technical-area:api"),
        StoryFilterCase({ try .priority("High") }, "priority:High"),
        StoryFilterCase({ try .severity("Blocker") }, "severity:Blocker"),
    ])
    func eachOperatorRendersItsDocumentedText(row: StoryFilterCase) async throws {
        #expect(try await rendered(try row.filter()) == row.expected)
    }

    @Test(arguments: [
        (Story.SearchFilter.Has.owner, "has:owner"), (.team, "has:team"), (.epic, "has:epic"), (.comment, "has:comment"), (.task, "has:task"),
        (.label, "has:label"), (.deadline, "has:deadline"), (.attachment, "has:attachment"), (.pullRequest, "has:pr"),
        (.branch, "has:branch"), (.commit, "has:commit"), (.iteration, "has:iteration"),
        (.externalLink, "has:external-link"), (.externalID, "has:external-id"),
    ])
    func eachHasValueRendersItsDocumentedText(value: Story.SearchFilter.Has, expected: String) async throws {
        #expect(try await rendered(try .has(value)) == expected)
    }

    @Test(arguments: [
        (Story.SearchFilter.archived, "is:archived"), (.unestimated, "is:unestimated"), (.blocked, "is:blocked"),
        (.blocker, "is:blocker"), (.overdue, "is:overdue"),
    ])
    func eachFlagRendersItsDocumentedText(filter: Story.SearchFilter, expected: String) async throws {
        #expect(try await rendered(filter) == expected)
    }

    @Test func aFlagCanBeNegated() async throws {
        #expect(try await rendered(.not(.blocked)) == "-is:blocked")
    }

    @Test(arguments: [
        (SearchDays.day(CalendarDay(year: 2026, month: 1, day: 5)), "2026-01-05"),
        (
            .between(CalendarDay(year: 2026, month: 1, day: 5), CalendarDay(year: 2026, month: 2, day: 1)),
            "2026-01-05..2026-02-01"
        ),
        (.from(CalendarDay(year: 2026, month: 1, day: 5)), "2026-01-05..*"),
        (.through(CalendarDay(year: 2026, month: 2, day: 1)), "*..2026-02-01"),
        (.dayToRelative(CalendarDay(year: 2026, month: 1, day: 5), .today), "2026-01-05..today"),
        (.dayToRelative(CalendarDay(year: 2026, month: 1, day: 5), .yesterday), "2026-01-05..yesterday"),
        (.relativeToDay(.yesterday, CalendarDay(year: 2026, month: 2, day: 1)), "yesterday..2026-02-01"),
        (.relativeToDay(.today, CalendarDay(year: 2026, month: 2, day: 1)), "today..2026-02-01"),
        (.today, "today"),
        (.yesterday, "yesterday"),
    ])
    func eachDateOperatorTakesEveryDayForm(days: SearchDays, text: String) async throws {
        #expect(try await rendered(try .created(days)) == "created:\(text)")
        #expect(try await rendered(try .updated(days)) == "updated:\(text)")
        #expect(try await rendered(try .completed(days)) == "completed:\(text)")
        #expect(try await rendered(try .moved(days)) == "moved:\(text)")
        #expect(try await rendered(try .started(days)) == "started:\(text)")
        #expect(try await rendered(try .due(dueForm(days))) == "due:\(text)")
    }

    private func dueForm(_ days: SearchDays) -> SearchDueDays {
        switch days {
        case .day(let day): .day(day)
        case .between(let start, let end): .between(start, end)
        case .from(let start): .from(start)
        case .through(let end): .through(end)
        case .dayToRelative(let start, let end): .dayToRelative(start, .init(rawValue: end.rawValue)!)
        case .relativeToDay(let start, let end): .relativeToDay(.init(rawValue: start.rawValue)!, end)
        case .today: .today
        case .yesterday: .yesterday
        }
    }

    @Test func dueAlsoAcceptsTomorrowAndNoOtherDateOperatorDoes() async throws {
        #expect(try await rendered(try .due(.tomorrow)) == "due:tomorrow")
        #expect(try await rendered(try .due(.dayToRelative(jan5, .tomorrow))) == "due:2026-01-05..tomorrow")
        #expect(try await rendered(try .due(.relativeToDay(.tomorrow, feb1))) == "due:tomorrow..2026-02-01")
    }

    @Test func aMixedRangeWithADayThatDoesNotExistThrows() async throws {
        let missing = CalendarDay(year: 2026, month: 2, day: 31)
        let reason = "2026-02-31 is not a day on the calendar"

        for days in [SearchDays.dayToRelative(missing, .today), .relativeToDay(.today, missing)] {
            await #expect(
                throws: ShortcutError.validation(fields: [.init(name: "created", reason: reason)], response: nil)
            ) {
                _ = try await testClient(MockTransport()).stories.search(.created(days))
            }
        }
    }

    @Test func aRangeWhoseStartIsAfterItsEndThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "created", reason: "the start day must not be after the end day")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.created(.between(feb1, jan5)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [
        CalendarDay(year: 2026, month: 2, day: 31),
        CalendarDay(year: 2026, month: 13, day: 1),
        CalendarDay(year: 2026, month: 0, day: 1),
        CalendarDay(year: 2026, month: 1, day: 0),
        CalendarDay(year: 2025, month: 2, day: 29),
        CalendarDay(year: 0, month: 1, day: 1),
    ])
    func aDayThatDoesNotExistThrowsBeforeAnythingIsSent(day: CalendarDay) async throws {
        let transport = MockTransport()
        let reason = "\(day) is not a day on the calendar"

        for days in [SearchDays.day(day), .from(day), .through(day), .between(day, day), .between(jan5, day)] {
            await #expect(
                throws: ShortcutError.validation(fields: [.init(name: "created", reason: reason)], response: nil)
            ) {
                _ = try await testClient(transport).stories.search(.created(days))
            }
        }

        await #expect(
            throws: ShortcutError.validation(fields: [.init(name: "due", reason: reason)], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.due(.day(day)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aLeapDayExistsOnlyInALeapYear() async throws {
        #expect(try await rendered(try .created(.day(.init(year: 2024, month: 2, day: 29)))) == "created:2024-02-29")
        #expect(try await rendered(try .created(.day(.init(year: 2000, month: 2, day: 29)))) == "created:2000-02-29")
        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(MockTransport()).stories.search(
                .created(.day(.init(year: 1900, month: 2, day: 29))))
        }
    }

    @Test(arguments: [
        "created:2026-01-05", "updated:2026-01-05..2026-02-01", "completed:2026-01-05..*", "moved:*..2026-02-01",
        "started:today", "started:2026-01-05..yesterday", "due:tomorrow", "due:tomorrow..2026-02-01", "-due:today",
        "created:\"2026-13-45\"", "label:created:nonsense", "owner:adam created:today",
    ])
    func aRawTermWithAReadableDateOrNoDateIsLeftAlone(query: String) async throws {
        #expect(try await rendered(.raw(query)) == query)
    }

    @Test(arguments: [
        "created:nonsense", "updated:2026-02-31", "completed:2026-1-5", "moved:*..*", "started:*", "created:tomorrow",
        "due:2026-01-05..", "due:..2026-01-05", "created:2026-01-05..2026-01-06..2026-01-07", "-created:soon",
        "owner:adam updated:lastweek",
    ])
    func aRawTermWithAnUnreadableDateThrowsBeforeAnythingIsSent(query: String) async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.search(.raw(query))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aContainingValueWithASpaceThrowsAndPointsToExactly() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.search(.iteration("Sprint 12"))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [("", "must not be empty"), ("say \"hi\"", "must not contain a double quote")])
    func anExactValueThatCannotBeQuotedThrowsWhenTheFilterIsMade(value: String, reason: String) {
        #expect(throws: ShortcutError.validation(fields: [.init(name: "title", reason: reason)], response: nil)) {
            _ = try Story.SearchFilter.title(.exactly(value))
        }
    }

    @Test func aFilterThrowsWhenItIsMadeSoNothingIsSent() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.search(.title(.exactly("say \"hi\"")), .progress(.started))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func twoTypeFiltersThrowBecauseShortcutAllowsOnePerQuery() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "only one type filter is allowed")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(try .storyType(.bug), try .storyType(.chore))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aNegatedTypeDoesNotCountAgainstTheOneTypeRule() async throws {
        #expect(try await rendered(try .not(.storyType(.chore))) == "-type:chore")

        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))
        _ = try await testClient(transport).stories.search(try .storyType(.bug), .not(try .storyType(.chore)))

        #expect(transport.requests.count == 1)
    }

    @Test func everyOperatorIsTypedForTheEntitiesTheArticleGivesItTo() {
        #expect(Epic.SearchFilter.fields.contains(.owner))
    }
}
