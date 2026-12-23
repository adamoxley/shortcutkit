import Foundation

struct UpdateAgentSessionRequest: APIRequest {
    typealias Response = AgentSession

    /// The body of the update: the version it was made from, then the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let version: Int
        let update: AgentSession.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(version, as: "version")
            try update.write(to: &body)
        }
    }

    let id: AgentSession.ID
    let body: Body

    var method: HTTPMethod { .patch(.json(body)) }
    var path: String { "/agent-sessions/\(id.rawValue.uuidString.lowercased())" }
}
