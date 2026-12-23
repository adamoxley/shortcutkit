struct SubscribeAgentSessionsRequest: APIRequest {
    typealias Response = AgentSession.Subscription

    let body: SubscribeAgentSessionsBody

    var method: HTTPMethod { .put(.json(body)) }
    var path: String { "/agent-sessions/subscription" }
}
