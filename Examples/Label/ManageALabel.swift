import Foundation
import ShortcutKit

/// Gets one label. Without a shape it is a `Label.Slim`. A missing label throws `.notFound`.
func printALabel(_ id: Label.ID, with client: ShortcutClient) async throws {
    let label = try await client.labels(id).get(.full)

    print("\(label.name): \(label.description)")
    print(label.color.map { "Color \($0)" } ?? "No color")
}

/// Creates a label from one typed value. Only the name is needed. A color is `#` and six hex digits, and one that isn't
/// throws `.validation` before anything is sent.
func createALabel(with client: ShortcutClient) async throws -> Label.Slim {
    try await client.labels.create(.init(name: "design", color: "#6515dd", description: "Design work."))
}

/// Changes some fields and leaves the rest. Only what you set is sent. A color can be set or cleared.
func recolorALabel(_ id: Label.ID, with client: ShortcutClient) async throws {
    _ = try await client.labels(id).update(with: .init(color: .clear, name: .set("ux")))
}

/// Archives a label, which is how it is left out of the default list.
func archiveALabel(_ id: Label.ID, with client: ShortcutClient) async throws {
    _ = try await client.labels(id).update(with: .init(archived: .set(true)))
}

/// Deletes a label. A missing one throws `.notFound`.
func deleteALabel(_ id: Label.ID, with client: ShortcutClient) async throws {
    try await client.labels(id).delete()
}
