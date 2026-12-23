import Foundation

struct CreateAgentActivityBody: Encodable, Sendable {
    let idempotencyKey: AgentSession.IdempotencyKey
    let turn: Int
    let draft: AgentActivity.Draft

    private enum CodingKeys: String, CodingKey {
        case turn, content, ephemeral, signal
        case idempotencyKey = "idempotency_key"
        case signalMetadata = "signal_metadata"
    }

    private enum ContentKeys: String, CodingKey {
        case type, body, action, parameter, result
    }

    private struct Option: Encodable {
        let label: String
        let value: String
    }

    private struct Metadata: Encodable {
        var options: [Option]?
        var url: URL?
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(idempotencyKey, forKey: .idempotencyKey)
        try container.encode(turn, forKey: .turn)

        var content = container.nestedContainer(keyedBy: ContentKeys.self, forKey: .content)

        switch draft.kind {
        case .thought(let text, let isEphemeral):
            try content.encode("thought", forKey: .type)
            try content.encode(text, forKey: .body)
            try encodeEphemeral(isEphemeral, in: &container)
        case .action(let step, let isEphemeral):
            try content.encode("action", forKey: .type)
            try content.encode(step.action, forKey: .action)
            try content.encode(step.parameter, forKey: .parameter)
            try content.encodeIfPresent(step.result, forKey: .result)
            try encodeEphemeral(isEphemeral, in: &container)
        case .question(let text, let ask):
            try content.encode("elicitation", forKey: .type)
            try content.encode(text, forKey: .body)
            try encode(ask, in: &container)
        case .response(let text):
            try content.encode("response", forKey: .type)
            try content.encode(text, forKey: .body)
        case .error(let text):
            try content.encode("error", forKey: .type)
            try content.encode(text, forKey: .body)
        }
    }

    private func encodeEphemeral(_ isEphemeral: Bool, in container: inout KeyedEncodingContainer<CodingKeys>) throws {
        if isEphemeral {
            try container.encode(true, forKey: .ephemeral)
        }
    }

    private func encode(
        _ ask: AgentActivity.Draft.Ask?,
        in container: inout KeyedEncodingContainer<CodingKeys>
    ) throws {
        switch ask {
        case .choose(let choices):
            try container.encode("select", forKey: .signal)
            try container.encode(
                Metadata(options: choices.map { Option(label: $0.label, value: $0.value) }), forKey: .signalMetadata)
        case .signIn(let url):
            try container.encode("auth", forKey: .signal)
            try container.encode(Metadata(url: url), forKey: .signalMetadata)
        case nil:
            break
        }
    }
}
