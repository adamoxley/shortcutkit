import Foundation
import ShortcutKit

/// Finds the epics a member owns that have been started. Each filter renders to its search operator, here
/// `owner:adam is:started`, from the member. An epic search accepts only the operators `Epic.SearchFilter` has, so one it
/// doesn't support, such as `.completed`, doesn't compile. A filter checks its value when it is made, so one `try` in
/// front of the call covers every filter written inside it.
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

/// Asks the search what it can narrow by, and what each field needs, so nothing is listed by hand. `Field.input` says
/// how to get the value: a lookup names the SDK call that lists it, and a choice lists every value that works. A
/// `Criterion` carries a value, and `try Epic.SearchFilter(criterion)` makes it a filter.
func listWhatAnEpicSearchCanNarrowBy(with client: ShortcutClient) async throws -> [Epic.SearchFilter] {
    var filters: [Epic.SearchFilter] = []

    for field in Epic.SearchFilter.fields {
        switch field.input {
        case .lookup(.members):
            for try await member in client.members.all() {
                filters.append(try field == .owner ? .owner(member) : .requester(member))
            }

        case .choices(let criteria):
            filters += try criteria.map { try Epic.SearchFilter($0) }

        default:
            break
        }
    }

    return filters
}
