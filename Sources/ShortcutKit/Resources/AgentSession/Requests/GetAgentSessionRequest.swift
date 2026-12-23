struct GetAgentSessionRequest: APIRequest {
    typealias Response = AgentSession

    let id: AgentSession.ID

    var method: HTTPMethod { .get }
    var path: String { "/agent-sessions/\(id.rawValue.uuidString.lowercased())" }
}
