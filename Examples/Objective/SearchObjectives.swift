import Foundation
import ShortcutKit

/// Searches words, and leaves out what you name. `.text` is sent as a quoted phrase and `.not` negates a filter. An
/// objective search has no operators of its own yet, so `.owner` and `.progress` don't compile on it.
func printActivationObjectivesThatAreNotDrafts(with client: ShortcutClient) async throws {
    let page = try await client.objectives.search(.text("activation"), .not(.text("draft")), limit: 25)

    for objective in page.items {
        print("#\(objective.id)  \(objective.name)")
    }
}

/// Walks every match with `for try await`. A search is an array of filters, so one is built from another with `+`.
func printEveryObjectiveAbout(_ words: String, with client: ShortcutClient) async throws {
    for try await objective in client.objectives.all(matching: [.text(words)]) {
        print("#\(objective.id)  \(objective.name)")
    }
}
