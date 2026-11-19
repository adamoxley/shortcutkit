import Foundation
import ShortcutKit

/// Finds the epics a member owns that have been started. Each filter renders to its search operator, here
/// `owner:adam is:started`. An epic search accepts only the operators `Epic.SearchFilter` has, so one it doesn't
/// support, such as `.completed`, doesn't compile.
func printAMembersStartedEpics(mention: String, with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(matching: [.owner(mention), .progress(.started)]) {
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
