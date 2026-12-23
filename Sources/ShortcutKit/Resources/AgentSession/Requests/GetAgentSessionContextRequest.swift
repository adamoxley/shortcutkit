struct GetAgentSessionContextRequest: APIRequest {
    typealias Response = AgentSession.Context

    let id: AgentSession.ID

    var method: HTTPMethod { .get }
    var path: String { "/agent-sessions/\(id.rawValue.uuidString.lowercased())/context" }
}
