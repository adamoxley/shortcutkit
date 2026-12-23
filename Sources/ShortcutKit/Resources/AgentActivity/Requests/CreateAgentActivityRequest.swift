struct CreateAgentActivityRequest: APIRequest {
    typealias Response = AgentActivity

    let session: AgentSession.ID
    let body: CreateAgentActivityBody

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/agent-sessions/\(session.rawValue.uuidString.lowercased())/activities" }
}
