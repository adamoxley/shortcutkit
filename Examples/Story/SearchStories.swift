import Foundation
import ShortcutKit

/// Finds the stories a member owns that have been started. Each filter renders to its search operator, here
/// `owner:adam is:started`, so you never write the operator yourself. A story search accepts only the operators
/// `Story.SearchFilter` has, so one it doesn't support, such as `.requester`, doesn't compile.
///
/// A filter checks its value when it is made, and one `try` in front of the call covers every filter written inside it.
func printAMembersStartedStories(member: Member.Full, with client: ShortcutClient) async throws {
    for try await story in try client.stories.all(matching: [.owner(member), .progress(.started)]) {
        print("#\(story.id)  \(story.name)")
    }
}

/// Finds stories completed on or after a day. A day has no time zone, so say which calendar and time zone to read an
/// instant in. The same instant can be on two different days in two zones.
func printStoriesCompletedThisWeek(with client: ShortcutClient) async throws {
    let calendar = Calendar.current

    guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: .now) else {
        return
    }

    let page = try await client.stories.search(
        [.completed(.from(CalendarDay(weekAgo, in: calendar)))], .full, limit: 50)

    for story in page.items {
        print("#\(story.id)  \(story.name)  [\(story.workflowState.name)]")
    }
}

/// Filters combine with AND, so one search cannot ask for "started or recently completed". Run two and combine what
/// they return. A filter made once can be used in both, and a search is an array of filters, so one is built from
/// another with `+`. A filter made on its own needs its own `try`.
func printStartedAndRecentlyCompleted(member: Member.Full, with client: ShortcutClient) async throws {
    let mine = try Story.SearchFilter.owner(member)
    let started = [mine] + [try .progress(.started)]
    let completed = [mine] + [try .completed(.from(CalendarDay(year: 2026, month: 11, day: 1)))]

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
    for try await story in try client.stories.all(matching: [.raw("label:\"\(label)\"")]) {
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

/// Combines many typed operators. A team and an epic are found by their identifiers. `.has` takes what a story has,
/// and a flag such as `.blocked` takes nothing. `.due` also accepts `.tomorrow`.
func printBlockedBugsDueSoon(team: Team.ID, epic: Epic.ID, with client: ShortcutClient) async throws {
    let search = try client.stories.all(
        matching: [
            .storyType(.bug),
            .team(team),
            .epic(epic),
            .has(.deadline),
            .due(.between(CalendarDay(year: 2026, month: 11, day: 20), CalendarDay(year: 2026, month: 11, day: 30))),
            .blocked,
            .not(.has(.owner)),
        ])

    for try await story in search {
        print("#\(story.id)  \(story.name)")
    }
}

/// Shows what happens to a value the search cannot use. The filter throws `.validation` as soon as it is made, naming
/// the operator and the reason, and nothing is sent. Here a quoted title has a double quote inside it, which the API
/// has no way to read, so the filter rejects it and never alters it.
func printWhyATitleWithAQuoteIsRejected(with client: ShortcutClient) async {
    do {
        _ = try await client.stories.search(.title(.exactly("say \"hi\"")), .progress(.started))
    } catch ShortcutError.validation(let fields?, _) {
        for field in fields {
            print("\(field.name) \(field.reason)")  // title must not contain a double quote
        }
    } catch {
        print("the search failed: \(error)")
    }
}

/// A search can be wrong as a whole when every filter in it is valid. Shortcut allows one `type:` per search, so two
/// throw `.validation` before anything is sent, and so does a search with no filters. The same `catch` handles a bad
/// value and a bad combination.
func printWhyTwoStoryTypesAreRejected(with client: ShortcutClient) async {
    do {
        _ = try await client.stories.search(.storyType(.bug), .storyType(.chore))
    } catch ShortcutError.validation(let fields?, _) {
        for field in fields {
            print("\(field.name) \(field.reason)")  // query only one type filter is allowed
        }
    } catch {
        print("the search failed: \(error)")
    }
}
