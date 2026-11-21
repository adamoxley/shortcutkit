import Foundation
import ShortcutKit

/// Walks every repository the workspace has connected. Without a shape each one is a `Repository.Slim`. The version
/// control routes are read-only.
func printEveryRepository(with client: ShortcutClient) async throws {
    for try await repository in client.repositories.all(.full) {
        print("\(repository.fullName)  \(repository.pullRequests.total) pull requests")
    }
}

/// The branches, commits and pull requests of a repository are listed on `branches`, `commits` and `pullRequests` of the
/// repository. Deleted branches and closed pull requests are left out unless you ask for them.
func printTheActivity(of repository: Repository.ID, with client: ShortcutClient) async throws {
    for try await branch in client.repositories(repository).branches.all(deleted: .include) {
        print("Branch: \(branch.name)")
    }

    for try await commit in client.repositories(repository).commits.all() {
        print("Commit: \(commit.message)")
    }

    for try await request in client.repositories(repository).pullRequests.all(closed: .include) {
        print("Pull request: \(request.title) (\(request.closed ? "closed" : "open"))")
    }
}

/// A story's branches, commits and pull requests are listed on that story, and the stories of a branch, commit or pull
/// request on `stories` of it. A pull request's default model is `PullRequest.Summary`, because the spec's pull request
/// has a `title` where `PullRequest.Slim` has a `name`.
func printTheWork(on story: Story.ID, with client: ShortcutClient) async throws {
    for try await request in client.stories(story).pullRequests.all() {
        print("\(request.title)  \(request.externalURL)")
    }
}
