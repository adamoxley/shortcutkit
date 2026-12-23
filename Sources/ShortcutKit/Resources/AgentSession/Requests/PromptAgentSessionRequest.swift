struct PromptAgentSessionRequest: APIRequest {
    typealias Response = AgentActivity

    let id: AgentSession.ID
    let body: PromptAgentSessionBody

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/agent-sessions/\(id.rawValue.uuidString.lowercased())/prompts" }
}
