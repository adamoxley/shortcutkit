import Foundation
import ShortcutKit

/// Searches words, and leaves out what you name. `.text` is sent as a quoted phrase and `.not` negates a filter. An
/// iteration search has no operators of its own yet, so `.owner` and `.progress` don't compile on it.
func printSprintIterationsThatAreNotDrafts(with client: ShortcutClient) async throws {
    let page = try await client.iterations.search(.text("sprint"), .not(.text("draft")), limit: 25)

    for iteration in page.items {
        print("#\(iteration.id)  \(iteration.name)")
    }
}

/// Walks every match with `for try await`. A search is an array of filters, so one is built from another with `+`.
func printEveryIterationAbout(_ words: String, with client: ShortcutClient) async throws {
    for try await iteration in try client.iterations.all(matching: [.text(words)]) {
        print("#\(iteration.id)  \(iteration.name)")
    }
}
