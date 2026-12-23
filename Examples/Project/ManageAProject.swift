import Foundation
import ShortcutKit

/// Gets one project. It is a `Project.Full`. A missing project throws `.notFound`.
func printAProject(_ id: Project.ID, with client: ShortcutClient) async throws {
    let project = try await client.projects(id).get()

    print(project.name)

    if let description = project.description {
        print(description)
    }
}

/// Creates a project from one typed value. Only the name is needed. A color is `#` and six hex digits, and one that
/// isn't throws `.validation` before anything is sent.
func createAProject(with client: ShortcutClient) async throws -> Project.Full {
    try await client.projects.create(.init(name: "Billing", abbreviation: "BIL", color: "#6515dd", iterationLength: 2))
}

/// Changes some fields and leaves the rest. Only what you set is sent. Some fields can be cleared, and followers can be
/// replaced as a whole or added to and removed from.
func tidyAProject(_ id: Project.ID, follower: Member.ID, with client: ShortcutClient) async throws {
    _ = try await client.projects(id).update(
        with: .init(abbreviation: .clear, followerIDs: .add([follower]), name: .set("Payments"))
    )
}

/// Deletes a project. A missing one throws `.notFound`.
func deleteAProject(_ id: Project.ID, with client: ShortcutClient) async throws {
    try await client.projects(id).delete()
}
