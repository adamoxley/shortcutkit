extension Epic {
    /// The fields of an epic that a call can ask for.
    ///
    /// The raw value is the API's name for the field. The same keys are decoded into ``Entity``, so what is requested
    /// and what is read cannot drift apart. The fields are sent in the order declared here.
    public enum Field: String, QueryField, CodingKey {
        case id, name, description
        case state = "epic_state"
        case healths, stories, owners, followers, comments, objectives
        case updatedAt = "updated_at"
        case completedAt = "completed_at"
        case appURL = "app_url"
        case isArchived = "archived"
        case isStarted = "started"
        case isCompleted = "completed"
        case deadline
        case plannedStartDate = "planned_start_date"
        case startedAt = "started_at"
        case requester, labels, teams, uri
        case externalID = "external_id"
        case createdAt = "created_at"
        case startedAtOverride = "started_at_override"
        case completedAtOverride = "completed_at_override"
        case mentionedMembers = "mentioned_members"
        case mentionedTeams = "mentioned_teams"
    }
}

extension Fields where Field == Epic.Field {
    /// The default: the name and the state, besides the `id` that is always asked for.
    public static var basic: Fields {
        [.name, .state]
    }

    /// What a list of epics shows: the state, health, the first entries and totals of the stories, owners, followers,
    /// comments and objectives, and when the epic last changed and was completed.
    public static var summary: Fields {
        [
            .name, .description, .state, .healths, .stories, .owners, .followers, .comments, .objectives, .updatedAt,
            .completedAt,
        ]
    }

    /// What an epic's page shows: everything in ``summary`` plus its flags, dates, requester, labels and teams.
    public static var detail: Fields {
        summary.adding(
            .appURL, .isArchived, .isStarted, .isCompleted, .deadline, .plannedStartDate, .startedAt, .requester,
            .labels, .teams
        )
    }
}
