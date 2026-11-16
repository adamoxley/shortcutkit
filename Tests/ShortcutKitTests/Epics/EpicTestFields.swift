import ShortcutKit

extension Fields where Field == Epic.Field {
    /// The fields a list of epics showed before shapes existed, kept so the list tests ask for a realistic selection.
    static var summary: Fields {
        [
            .name, .description, .state, .healths, .stories, .owners, .followers, .comments, .objectives, .updatedAt,
            .completedAt,
        ]
    }

    /// The summary plus an epic's flags, dates, requester, labels and teams.
    static var detail: Fields {
        summary.adding(
            .appURL, .isArchived, .isStarted, .isCompleted, .deadline, .plannedStartDate, .startedAt, .requester,
            .labels, .teams
        )
    }
}
