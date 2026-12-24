import Foundation

struct PromptAgentSessionBody: Encodable, Sendable {
    let idempotencyKey: AgentSession.IdempotencyKey
    let turn: Int
    let prompt: AgentSession.Prompt

    private enum CodingKeys: String, CodingKey {
        case turn, body, signal
        case idempotencyKey = "idempotency_key"
        case inReplyTo = "in_reply_to"
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(idempotencyKey, forKey: .idempotencyKey)
        try container.encode(turn, forKey: .turn)
        try container.encode(prompt.text, forKey: .body)

        switch prompt.kind {
        case .message:
            break
        case .answer(let question):
            try container.encode(question, forKey: .inReplyTo)
        case .stop:
            try container.encode("stop", forKey: .signal)
        }
    }
}
