import Foundation

/// A conversation between people and an agent about one story or epic.
///
/// A session moves forward in turns. A person's prompt starts a turn, and the agent answers it with activities. The
/// session shows the agent's plan, its actions, its questions and its result in the story's or epic's activity feed.
///
/// ```swift
/// let page = try await client.agentSessions.list(on: .story(id))
/// ```
public struct AgentSession: Hashable, Sendable, Decodable {
    /// The identifier of a session. The API's session ids are UUIDs.
    public typealias ID = Identifier<AgentSession, UUID>

    /// The session's identifier.
    public let id: ID

    /// The story or epic the session is on.
    public let target: Target

    /// The workspace the session is in.
    public let workspaceID: Whoami.Workspace.ID

    /// The agent's installation in the workspace.
    public let installationID: AgentInstallation.ID

    /// The agent's member.
    public let agentMemberID: Member.ID

    /// The member who started the session. It is the agent when the agent started it.
    public let createdBy: Member.ID

    /// The comment that started the session, or `nil` when no comment did.
    public let threadCommentID: Comment.ID?

    /// Where the current turn stands.
    public let status: Status

    /// The current turn, counted from 1. A person's prompt starts a turn and the agent answers it.
    public let turn: Int

    /// The session's version. It goes up with every change to the session, and an update names the version it was
    /// made from.
    public let version: Int

    /// The agent's plan, in order.
    public let plan: [PlanItem]

    /// The links the agent attached to the session.
    public let externalURLs: [ExternalURL]

    /// Why the session closed, or `nil` while it is open. A closed session refuses every write.
    public let closedReason: ClosedReason?

    /// When the session was started.
    public let createdAt: Date

    /// When the session last changed.
    public let updatedAt: Date

    /// When the agent last posted an activity, or `nil` before it has.
    public let lastAgentActivityAt: Date?

    /// When Shortcut first delivered the current turn's event to the agent, or `nil` before it has.
    public let firstDeliveryAt: Date?

    /// When the agent first answered the current turn, or `nil` before it has.
    public let acknowledgedAt: Date?

    /// When a person asked the agent to stop the current turn, or `nil`. It is cleared when the turn ends.
    public let stopRequestedAt: Date?

    /// When delivering the current turn's event to the agent last failed, or `nil`.
    public let lastDeliveryFailedAt: Date?

    /// Why that delivery failed, or `nil`.
    public let lastDeliveryError: String?

    private enum CodingKeys: String, CodingKey {
        case id, status, turn, version, plan
        case entityType = "entity_type"
        case entityID = "entity_id"
        case workspaceID = "workspace_id"
        case installationID = "installation_id"
        case agentMemberID = "agent_member_id"
        case createdBy = "created_by"
        case threadCommentID = "thread_comment_id"
        case externalURLs = "external_urls"
        case closedReason = "closed_reason"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case lastAgentActivityAt = "last_agent_activity_at"
        case firstDeliveryAt = "first_delivery_at"
        case acknowledgedAt = "acknowledged_at"
        case stopRequestedAt = "stop_requested_at"
        case lastDeliveryFailedAt = "last_delivery_failed_at"
        case lastDeliveryError = "last_delivery_error"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(ID.self, forKey: .id)
        target = try Target(
            type: container.decode(String.self, forKey: .entityType),
            id: container.decode(Int.self, forKey: .entityID),
            codingPath: container.codingPath + [CodingKeys.entityType]
        )
        workspaceID = try container.decode(Whoami.Workspace.ID.self, forKey: .workspaceID)
        installationID = try container.decode(AgentInstallation.ID.self, forKey: .installationID)
        agentMemberID = try container.decode(Member.ID.self, forKey: .agentMemberID)
        createdBy = try container.decode(Member.ID.self, forKey: .createdBy)
        threadCommentID = try container.decodeIfPresent(Comment.ID.self, forKey: .threadCommentID)
        status = try container.decode(Status.self, forKey: .status)
        turn = try container.decode(Int.self, forKey: .turn)
        version = try container.decode(Int.self, forKey: .version)
        plan = try container.decode([PlanItem].self, forKey: .plan)
        externalURLs = try container.decode([ExternalURL].self, forKey: .externalURLs)
        closedReason = try container.decodeIfPresent(ClosedReason.self, forKey: .closedReason)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        lastAgentActivityAt = try container.decodeIfPresent(Date.self, forKey: .lastAgentActivityAt)
        firstDeliveryAt = try container.decodeIfPresent(Date.self, forKey: .firstDeliveryAt)
        acknowledgedAt = try container.decodeIfPresent(Date.self, forKey: .acknowledgedAt)
        stopRequestedAt = try container.decodeIfPresent(Date.self, forKey: .stopRequestedAt)
        lastDeliveryFailedAt = try container.decodeIfPresent(Date.self, forKey: .lastDeliveryFailedAt)
        lastDeliveryError = try container.decodeIfPresent(String.self, forKey: .lastDeliveryError)
    }
}
