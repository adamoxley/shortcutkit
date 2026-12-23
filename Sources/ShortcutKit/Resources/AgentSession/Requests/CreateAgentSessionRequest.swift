struct CreateAgentSessionRequest: APIRequest {
    typealias Response = AgentSession

    let body: CreateAgentSessionBody

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/agent-sessions" }
}
