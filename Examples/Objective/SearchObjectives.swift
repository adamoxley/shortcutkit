import Foundation
import ShortcutKit

/// Searches words, and leaves out what you name. `.text` is sent as a quoted phrase and `.not` negates a filter. An
/// objective search takes `id`, `title`, the date operators and `archived`, so `.owner` and `.progress`
/// don't compile on it.
func printActivationObjectivesThatAreNotDrafts(with client: ShortcutClient) async throws {
    let page = try await client.objectives.search(.text("activation"), .not(.text("draft")), limit: 25)

    for objective in page.items {
        print("#\(objective.id)  \(objective.name)")
    }
}

/// Walks every match with `for try await`. A search is an array of filters, so one is built from another with `+`.
func printEveryObjectiveAbout(_ words: String, with client: ShortcutClient) async throws {
    for try await objective in try client.objectives.all(matching: [.text(words)]) {
        print("#\(objective.id)  \(objective.name)")
    }
}

/// Finds objectives by date. `.completed` and `.started` search the Target Date and Start Date the web app shows.
func printObjectivesTargetedForNextYear(with client: ShortcutClient) async throws {
    let year = CalendarDay(year: 2027, month: 1, day: 1)
    let next = CalendarDay(year: 2027, month: 12, day: 31)

    let completedThatYear = try client.objectives.all(matching: [.completed(.between(year, next)), .not(.archived)])

    for try await objective in completedThatYear {
        print("#\(objective.id)  \(objective.name)")
    }
}
