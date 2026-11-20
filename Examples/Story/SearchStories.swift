import Foundation
import ShortcutKit

/// Finds the stories a member owns that have been started. Each filter renders to its search operator, here
/// `owner:adam is:started`, so you never write the operator yourself. A story search accepts only the operators
/// `Story.SearchFilter` has, so one it doesn't support, such as `.requester`, doesn't compile.
func printAMembersStartedStories(mention: String, with client: ShortcutClient) async throws {
    let search: [Story.SearchFilter] = [.owner(mention), .progress(.started)]

    for try await story in client.stories.all(matching: search) {
        print("#\(story.id)  \(story.name)")
    }
}

/// Finds stories completed on or after a day. A day has no time zone, so say which calendar and time zone to read an
/// instant in. The same instant can be on two different days in two zones.
func printStoriesCompletedThisWeek(with client: ShortcutClient) async throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current

    let weekAgo = calendar.date(byAdding: .day, value: -7, to: .now) ?? .now
    let page = try await client.stories.search(
        [.completed(.from(CalendarDay(weekAgo, in: calendar)))], .full, limit: 50)

    for story in page.items {
        print("#\(story.id)  \(story.name)  [\(story.workflowState.name)]")
    }
}

/// Filters combine with AND, so one search cannot ask for "started or recently completed". Run two and combine what
/// they return. A search is an array of filters, so one is built from another with `+`.
func printStartedAndRecentlyCompleted(mention: String, with client: ShortcutClient) async throws {
    let mine: [Story.SearchFilter] = [.owner(mention)]
    let started = mine + [.progress(.started)]
    let completed = mine + [.completed(.from(CalendarDay(year: 2026, month: 11, day: 1)))]

    for search in [started, completed] {
        for try await story in client.stories.all(matching: search) {
            print("#\(story.id)  \(story.name)")
        }
    }
}

/// Negates a filter, and searches free text. `.text` is sent as a quoted phrase, so it can't add an operator.
func printStoriesNotStartedThatMentionAnEmail(with client: ShortcutClient) async throws {
    let page = try await client.stories.search(.not(.progress(.started)), .text("welcome email"))

    for story in page.items {
        print("#\(story.id)  \(story.name)")
    }
}

/// Uses an operator the SDK doesn't model. A raw filter is added to the query as written, and the SDK doesn't read
/// it, so Shortcut's search operator documentation is the reference. An empty one throws `.validation`.
func printStoriesWithALabel(_ label: String, with client: ShortcutClient) async throws {
    for try await story in client.stories.all(matching: [.raw("label:\"\(label)\"")]) {
        print("#\(story.id)  \(story.name)")
    }
}

/// Pages by hand. A later page takes only the cursor, because it already stands for the search and the limit.
func printASearchAPageAtATime(_ search: [Story.SearchFilter], with client: ShortcutClient) async throws {
    var page = try await client.stories.search(search, limit: 25)

    while true {
        for story in page.items {
            print("#\(story.id)  \(story.name)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.stories.search(after: cursor)
    }
}

/// Combines many typed operators. Names that are one word are written as they are, and a name with spaces says it is
/// exact. `.has` takes what a story has, and a flag such as `.blocked` takes nothing. `.due` also accepts `.tomorrow`.
func printBlockedBugsDueSoon(with client: ShortcutClient) async throws {
    let search: [Story.SearchFilter] = [
        .storyType(.bug),
        .team(.exactly("Growth")),
        .epic(.exactly("Launch the new onboarding")),
        .has(.deadline),
        .due(.between(CalendarDay(year: 2026, month: 11, day: 20), CalendarDay(year: 2026, month: 11, day: 30))),
        .blocked,
        .not(.has(.owner)),
    ]

    for try await story in client.stories.all(matching: search) {
        print("#\(story.id)  \(story.name)")
    }
}
