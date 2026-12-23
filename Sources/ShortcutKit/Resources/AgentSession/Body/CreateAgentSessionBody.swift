struct CreateAgentSessionBody: Encodable, Sendable {
    let target: AgentSession.Target
    let idempotencyKey: AgentSession.IdempotencyKey

    private enum CodingKeys: String, CodingKey {
        case idempotencyKey = "idempotency_key"
        case entityType = "entity_type"
        case entityID = "entity_id"
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(target.entityType, forKey: .entityType)
        try container.encode(target.entityID, forKey: .entityID)
        try container.encode(idempotencyKey, forKey: .idempotencyKey)
    }
}
