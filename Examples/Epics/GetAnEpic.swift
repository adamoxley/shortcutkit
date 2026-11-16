import Foundation
import ShortcutKit

/// Prints one epic's detail. An id is its own type, so an `Epic.ID` can't be passed where a `Story.ID` is expected.
func showEpic(_ number: Int, with client: ShortcutClient) async throws {
    do {
        let epic = try await client.epics.get(Epic.ID(number), fields: .detail)

        print("#\(epic.id)  \(epic.name ?? "(unnamed)")")
        print("state:     \(epic.state?.name ?? "none")")
        print("deadline:  \(epic.deadline.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? "none")")
        print("requester: \(epic.requester?.name ?? "none")")
        print("owners:    \(epic.owners?.items.compactMap(\.name).joined(separator: ", ") ?? "none")")
        print("labels:    \(epic.labels?.items.compactMap(\.name).joined(separator: ", ") ?? "none")")
        print("url:       \(epic.appURL?.absoluteString ?? "none")")
    } catch ShortcutError.notFound {
        print("There is no epic \(number).")
    }
}
