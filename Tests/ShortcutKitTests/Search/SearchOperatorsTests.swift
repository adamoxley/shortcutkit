import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

/// Shortcut's search operators, from https://www.shortcut.com/help/fields-and-features/search-operators and the
/// operator list in its web app. Each typed operator renders the text Shortcut documents for it.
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
        (Story.SearchFilter.id(Story.ID(123)), "id:123"),
        (.storyType(.bug), "type:bug"),
        (.storyType(.feature), "type:feature"),
        (.storyType(.chore), "type:chore"),
        (.estimate(4), "estimate:4"),
        (.state(.exactly("ready for dev")), "state:\"ready for dev\""),
        (.state("done"), "state:done"),
        (.progress(.backlog), "is:backlog"),
        (.progress(.started), "is:started"),
        (.progress(.unstarted), "is:unstarted"),
        (.progress(.done), "is:done"),
        (.team(.exactly("Engineering")), "team:\"Engineering\""),
        (.label("release"), "label:release"),
        (.label(.exactly("in review")), "label:\"in review\""),
        (.epic("growth"), "epic:growth"),
        (.epic(.exactly("growth hacks")), "epic:\"growth hacks\""),
        (.objective(.exactly("Q1 Goals")), "objective:\"Q1 Goals\""),
        (.workflow(.exactly("Standard")), "workflow:\"Standard\""),
        (.iteration(.exactly("Sprint 12")), "iteration:\"Sprint 12\""),
        (.owner("johnsmith"), "owner:johnsmith"),
        (.requester("johnsmith"), "requester:johnsmith"),
        (.title("hello"), "title:hello"),
        (.title(.exactly("hello world")), "title:\"hello world\""),
        (.description("hello"), "description:hello"),
        (.comment(.exactly("looks good")), "comment:\"looks good\""),
        (.pullRequest(42), "pr:42"),
        (
            .pullRequest(.url(URL(string: "https://github.com/acme/app/pull/42")!)),
            "pr:https://github.com/acme/app/pull/42"
        ),
        (.branch("feature-x"), "branch:feature-x"),
        (.commit(.hash("abc123def456")), "commit:abc123def456"),
        (
            .commit(.url(URL(string: "https://github.com/acme/app/commit/abc")!)),
            "commit:https://github.com/acme/app/commit/abc"
        ),
        (.externalLink(URL(string: "https://example.com/issues/42")!), "external-link:https://example.com/issues/42"),
        (.externalID("JIRA-42"), "external-id:JIRA-42"),
        (.skillSet("iOS"), "skill-set:iOS"),
        (.productArea(.exactly("Mobile app")), "product-area:\"Mobile app\""),
        (.technicalArea("api"), "technical-area:api"),
        (.priority("High"), "priority:High"),
        (.severity("Blocker"), "severity:Blocker"),
    ])
    func eachOperatorRendersItsDocumentedText(filter: Story.SearchFilter, expected: String) async throws {
        #expect(try await rendered(filter) == expected)
    }

    @Test(arguments: [
        (SearchOperators.Has.owner, "has:owner"), (.epic, "has:epic"), (.comment, "has:comment"), (.task, "has:task"),
        (.label, "has:label"), (.deadline, "has:deadline"), (.attachment, "has:attachment"), (.pullRequest, "has:pr"),
        (.branch, "has:branch"), (.commit, "has:commit"), (.iteration, "has:iteration"),
        (.externalLink, "has:external-link"), (.externalID, "has:external-id"),
    ])
    func eachHasValueRendersItsDocumentedText(value: SearchOperators.Has, expected: String) async throws {
        #expect(try await rendered(.has(value)) == expected)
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
        #expect(try await rendered(.created(days)) == "created:\(text)")
        #expect(try await rendered(.updated(days)) == "updated:\(text)")
        #expect(try await rendered(.completed(days)) == "completed:\(text)")
        #expect(try await rendered(.moved(days)) == "moved:\(text)")
        #expect(try await rendered(.started(days)) == "started:\(text)")
        #expect(try await rendered(.due(dueForm(days))) == "due:\(text)")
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
        #expect(try await rendered(.due(.tomorrow)) == "due:tomorrow")
        #expect(try await rendered(.due(.dayToRelative(jan5, .tomorrow))) == "due:2026-01-05..tomorrow")
        #expect(try await rendered(.due(.relativeToDay(.tomorrow, feb1))) == "due:tomorrow..2026-02-01")
    }

    @Test func aMixedRangeWithADayThatDoesNotExistThrows() async throws {
        let missing = CalendarDay(year: 2026, month: 2, day: 31)
        let reason = "2026-02-31 is not a day on the calendar"

        for days in [SearchDays.dayToRelative(missing, .today), .relativeToDay(.today, missing)] {
            await #expect(
                throws: ShortcutError.validation(fields: [.init(name: "query[0]", reason: reason)], response: nil)
            ) {
                _ = try await testClient(MockTransport()).stories.search(.created(days))
            }
        }
    }

    @Test func aRangeWhoseStartIsAfterItsEndThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query[0]", reason: "the start day must not be after the end day")], response: nil)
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
                throws: ShortcutError.validation(fields: [.init(name: "query[0]", reason: reason)], response: nil)
            ) {
                _ = try await testClient(transport).stories.search(.created(days))
            }
        }

        await #expect(
            throws: ShortcutError.validation(fields: [.init(name: "query[0]", reason: reason)], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.due(.day(day)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aLeapDayExistsOnlyInALeapYear() async throws {
        #expect(try await rendered(.created(.day(.init(year: 2024, month: 2, day: 29)))) == "created:2024-02-29")
        #expect(try await rendered(.created(.day(.init(year: 2000, month: 2, day: 29)))) == "created:2000-02-29")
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
            _ = try await testClient(transport).stories.search(.epic("growth hacks"))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: ["", "say \"hi\""])
    func anExactValueThatCannotBeQuotedThrowsBeforeAnythingIsSent(value: String) async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.search(.title(.exactly(value)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func twoTypeFiltersThrowBecauseShortcutAllowsOnePerQuery() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "only one type filter is allowed")], response: nil)
        ) {
            _ = try await testClient(transport).stories.search(.storyType(.bug), .storyType(.chore))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aNegatedTypeDoesNotCountAgainstTheOneTypeRule() async throws {
        #expect(try await rendered(.not(.storyType(.chore))) == "-type:chore")

        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))
        _ = try await testClient(transport).stories.search(.storyType(.bug), .not(.storyType(.chore)))

        #expect(transport.requests.count == 1)
    }

    @Test func everyOperatorIsTypedForTheEntitiesTheArticleGivesItTo() {
        #expect(Epic.SearchFilter.operators.contains("owner"))
        #expect(!Epic.SearchFilter.operators.contains("storyType"))
        #expect(Iteration.SearchFilter.operators == ["id", "team", "title"])
        #expect(
            Objective.SearchFilter.operators == [
                "id", "title", "description", "created", "updated", "started", "completed", "archived",
            ])
        #expect(!Objective.SearchFilter.operators.contains("owner"))
    }
}
