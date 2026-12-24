import Foundation
import ShortcutKit

/// A member with its agent capabilities. `agent` is `nil` for a person.
@Entity(Member.Field.self)
struct MemberOrAgent {
    let id: Member.ID
    let name: String
    let agent: Member.Agent?
}

/// Prints each agent in the workspace with whether it can be assigned and mentioned.
func printTheAgents(with client: ShortcutClient) async throws {
    for try await member in client.members.all(MemberOrAgent.self, limit: 100) {
        guard let agent = member.agent else {
            continue
        }

        print("\(member.name): assignable \(agent.isAssignable), mentionable \(agent.isMentionable)")
    }
}
