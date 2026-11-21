import Foundation
import ShortcutKit

/// Walks every project with `for try await`, which fetches a page at a time as you read. Without a shape each one is a
/// `Project.Slim`. Archived projects are left out unless you ask for them.
func printEveryProject(with client: ShortcutClient) async throws {
    for try await project in client.projects.all() {
        print("#\(project.id)  \(project.name)")
    }
}

/// `.full` returns a `Project.Full`, whose embedded lists hold the first few followers and stories: read a list's total
/// for the count.
func printEveryProjectWithItsSize(with client: ShortcutClient) async throws {
    let projects = client.projects.all(.full, limit: 50, order: .descending(.updatedAt), archived: .include)

    for try await project in projects {
        print("\(project.name)  \(project.stories.total) stories, \(project.followers.total) followers")
    }
}

/// The followers and stories of one project are listed on `followers` and `stories` of that project, and the projects of
/// a workflow on `projects` of the workflow.
func printTheFollowersAndStories(of project: Project.ID, with client: ShortcutClient) async throws {
    for try await follower in client.projects(project).followers.all() {
        print("Follower: \(follower.name)")
    }

    for try await story in client.projects(project).stories.all() {
        print("Story: \(story.name)")
    }
}
