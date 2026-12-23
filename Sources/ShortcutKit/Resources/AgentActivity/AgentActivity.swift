import Foundation

/// One step in a session: a prompt from a person, or a thought, an action, a question, a response or an error from the
/// agent.
///
/// ```swift
/// let page = try await client.agentSessions(id).activities.list()
/// ```
public struct AgentActivity: Hashable, Sendable, Decodable {
    /// The identifier of an activity. The API's activity ids are UUIDs.
    public typealias ID = Identifier<AgentActivity, UUID>

    /// The activity's identifier.
    public let id: ID

    /// The session the activity belongs to.
    public let sessionID: AgentSession.ID

    /// The workspace the session is in.
    public let workspaceID: Whoami.Workspace.ID

    /// The activity's place in its session, counted from 1. It orders the activities, and a later read can ask for
    /// those that come after it.
    public let sequence: Int

    /// The turn the activity belongs to.
    public let turn: Int

    /// Who posted the activity: the person for a prompt and the agent's member for everything else.
    public let authorID: Member.ID

    /// The question this activity answers, or `nil` when it answers none.
    public let inReplyTo: AgentActivity.ID?

    /// What the activity says.
    public let content: Content

    /// What the activity asks of the person, or `nil` when it asks nothing.
    public let signal: Signal?

    /// Whether the activity is replaced by the agent's next one. Only a thought or an action can be.
    public let isEphemeral: Bool

    /// Whether the agent's next activity replaced this one. One day later the API replaces its content with the text
    /// "Temporary activity expired".
    public let isSuperseded: Bool

    /// When the activity was posted.
    public let createdAt: Date

    private enum CodingKeys: String, CodingKey {
        case id, sequence, turn, content, signal, ephemeral, superseded
        case sessionID = "session_id"
        case workspaceID = "workspace_id"
        case authorID = "author_id"
        case inReplyTo = "in_reply_to"
        case signalMetadata = "signal_metadata"
        case createdAt = "created_at"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(ID.self, forKey: .id)
        sessionID = try container.decode(AgentSession.ID.self, forKey: .sessionID)
        workspaceID = try container.decode(Whoami.Workspace.ID.self, forKey: .workspaceID)
        sequence = try container.decode(Int.self, forKey: .sequence)
        turn = try container.decode(Int.self, forKey: .turn)
        authorID = try container.decode(Member.ID.self, forKey: .authorID)
        inReplyTo = try container.decodeIfPresent(AgentActivity.ID.self, forKey: .inReplyTo)
        content = try container.decode(Content.self, forKey: .content)
        signal = try Signal(
            name: container.decodeIfPresent(String.self, forKey: .signal),
            metadata: container.decodeIfPresent(Signal.Metadata.self, forKey: .signalMetadata)
        )
        isEphemeral = try container.decode(Bool.self, forKey: .ephemeral)
        isSuperseded = try container.decode(Bool.self, forKey: .superseded)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }
}
