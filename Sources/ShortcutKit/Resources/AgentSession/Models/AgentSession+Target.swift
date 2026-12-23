import Foundation

extension AgentSession {
    /// The story or epic a session is on.
    ///
    /// ```swift
    /// let page = try await client.agentSessions.list(on: .epic(epicID))
    /// ```
    public enum Target: Hashable, Sendable {
        case story(Story.ID)
        case epic(Epic.ID)

        /// The `entity_type` the API names the kind of target with.
        var entityType: String {
            switch self {
            case .story: "story"
            case .epic: "epic"
            }
        }

        /// The `entity_id` the API names the target with.
        var entityID: Int {
            switch self {
            case .story(let id): id.rawValue
            case .epic(let id): id.rawValue
            }
        }

        /// The target as the query of a list.
        var queryItems: [URLQueryItem] {
            [
                URLQueryItem(name: "entity_type", value: entityType),
                URLQueryItem(name: "entity_id", value: "\(entityID)"),
            ]
        }

        /// - Throws: ``DecodingError`` when `type` is neither `story` nor `epic`, the two kinds the API has.
        init(type: String, id: Int, codingPath: [any CodingKey]) throws {
            switch type {
            case "story": self = .story(Story.ID(id))
            case "epic": self = .epic(Epic.ID(id))
            default:
                throw DecodingError.dataCorrupted(
                    .init(codingPath: codingPath, debugDescription: "\(type) is not a kind of session target")
                )
            }
        }
    }
}
