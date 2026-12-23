import Foundation
import ShortcutKit

/// Finds the epics a member owns that have been started. Each filter renders to its search operator, here `owner:adam
/// is:started`, from the member. An epic search accepts only the operators `Epic.SearchFilter` has, so one it doesn't
/// support, such as `.completed`, doesn't compile. A filter checks its value when it is made, so one `try` in front of
/// the call covers every filter written inside it.
func printAMembersStartedEpics(member: Member.Full, with client: ShortcutClient) async throws {
    for try await epic in try client.epics.all(matching: [.owner(member), .progress(.started)]) {
        print("#\(epic.id)  \(epic.name)")
    }
}

/// Searches words, and leaves out what you name. `.text` is sent as a quoted phrase, and `.not` negates a filter.
func printEpicsAboutOnboardingThatAreNotDone(with client: ShortcutClient) async throws {
    let page = try await client.epics.search(.text("onboarding"), .not(.progress(.done)), limit: 25)

    for epic in page.items {
        print("#\(epic.id)  \(epic.name)")
    }
}

/// Pages by hand. A later page takes only the cursor, because it already stands for the filters and the limit.
func printAnEpicSearchAPageAtATime(_ filters: [Epic.SearchFilter], with client: ShortcutClient) async throws {
    var page = try await client.epics.search(filters, limit: 25)

    while true {
        for epic in page.items {
            print("#\(epic.id)  \(epic.name)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epics.search(after: cursor)
    }
}

/// Finds the epics of a team by the team's name. A team filter takes the team's identifier, so list the teams and pick
/// the one you want, then search with its `id`. Prints lines such as `#46  Onboarding revamp`.
func printTheOpenEpicsOfATeam(named name: String, with client: ShortcutClient) async throws {
    for try await team in client.teams.all() where team.name == name {
        for try await epic in try client.epics.all(matching: [.team(team.id), .not(.progress(.done))]) {
            print("#\(epic.id)  \(epic.name)")
        }

        return
    }

    print("No team is named \(name)")
}

/// Finds the epics due in the first quarter of 2027 that are not done. Filters combine with AND, so each one narrows the
/// result further, and `.due` takes the first and last day of the range.
func printEpicsDueInTheFirstQuarter(with client: ShortcutClient) async throws {
    let start = CalendarDay(year: 2027, month: 1, day: 1)
    let end = CalendarDay(year: 2027, month: 3, day: 31)

    for try await epic in try client.epics.all(matching: [.due(.between(start, end)), .not(.progress(.done))]) {
        print("#\(epic.id)  \(epic.name)")
    }
}
