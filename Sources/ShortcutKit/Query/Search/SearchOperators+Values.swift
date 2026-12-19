import Foundation

/// An operator whose value is a member, written as `name:mention` with the member's mention name.
public protocol SearchMentionOperator: SearchOperator where Value == Member.Full {
    // `operatorName` is the requirement of `SearchOperator`.
}

extension SearchMentionOperator {
    public static func term(for member: Member.Full) -> SearchTerm {
        let mention = member.mentionName
        let isInvalid = mention.contains(where: \.isWhitespace)

        return SearchTerm(
            "\(operatorName):\(mention)",
            operatorName: operatorName,
            problem: isInvalid ? "a mention name must not contain whitespace" : nil)
    }
}

extension SearchOperators {
    /// `owner:<mention name>`: what is owned by a member, by the member's mention name without the `@`. Accepted by
    /// stories and epics. The API finds nothing for a member's identifier.
    ///
    /// A mention name with whitespace in it makes the search throw ``ShortcutError/validation(fields:response:)`` before
    /// anything is sent. The API reads the mention name with its case, so `owner:Adam` does not find `adam`'s work.
    public enum Owner: SearchMentionOperator { public static let operatorName = "owner" }

    /// `requester:<mention name>`: what was requested by a member, by the member's mention name without the `@`.
    /// Accepted by stories and epics.
    public enum Requester: SearchMentionOperator { public static let operatorName = "requester" }

    /// `id:`: the one entity with this identifier. The filter takes the identifier type of the resource it searches,
    /// such as `Story.ID`. Accepted by stories, epics, iterations and objectives.
    public enum EntityID: SearchOperator {
        public typealias Value = Int
        public static let operatorName = "id"

        public static func term(for id: Int) -> SearchTerm {
            SearchTerm("id:\(id)", operatorName: "id")
        }
    }

    /// `team:<identifier>`: what is associated with a team, by ``Team/ID``. The API reads the team's display name too,
    /// and the SDK does not offer it, because a team can be renamed. Accepted by stories, epics and iterations.
    public enum Team: SearchOperator {
        public typealias Value = ShortcutKit.Team.ID
        public static let operatorName = "team"

        public static func term(for id: ShortcutKit.Team.ID) -> SearchTerm {
            SearchTerm("team:\(id.rawValue.uuidString.lowercased())", operatorName: "team")
        }
    }

    /// `objective:<identifier>`: stories in the epics of an objective, and the epics of it, by ``Objective/ID``.
    /// Accepted by stories and epics.
    public enum Objective: SearchOperator {
        public typealias Value = ShortcutKit.Objective.ID
        public static let operatorName = "objective"

        public static func term(for id: ShortcutKit.Objective.ID) -> SearchTerm {
            SearchTerm("objective:\(id.rawValue)", operatorName: "objective")
        }
    }

    /// `label:`: what has a label, by the label's name. Accepted by stories and epics.
    ///
    /// A story in an epic does not inherit the epic's labels. The API finds nothing for a label's identifier.
    public enum Label: SearchOperator {
        public typealias Value = ShortcutKit.Label.Full
        public static let operatorName = "label"

        public static func term(for label: ShortcutKit.Label.Full) -> SearchTerm {
            let quoted = SearchTerm.quoted(label.name)

            return SearchTerm("label:\(quoted.text)", operatorName: "label", problem: quoted.problem)
        }
    }

    /// `state:<identifier>`: stories in a workflow state, by ``WorkflowState/ID``. The API reads the state's name too, and
    /// the SDK does not offer it, because a state can be renamed. Accepted by stories.
    public enum WorkflowState: SearchOperator {
        public typealias Value = ShortcutKit.WorkflowState.ID
        public static let operatorName = "state"

        public static func term(for id: ShortcutKit.WorkflowState.ID) -> SearchTerm {
            SearchTerm("state:\(id.rawValue)", operatorName: "state")
        }
    }

    /// `state:<identifier>`: epics in an epic state, by ``Epic/State/ID``. Accepted by epics.
    public enum EpicState: SearchOperator {
        public typealias Value = ShortcutKit.Epic.State.ID
        public static let operatorName = "state"

        public static func term(for id: ShortcutKit.Epic.State.ID) -> SearchTerm {
            SearchTerm("state:\(id.rawValue)", operatorName: "state")
        }
    }

    /// `epic:<identifier>`: stories in an epic, by ``Epic/ID``. Words in the epic's title find it too, and the SDK does
    /// not offer them here, because a title can change. Accepted by stories.
    public enum Epic: SearchOperator {
        public typealias Value = ShortcutKit.Epic.ID
        public static let operatorName = "epic"

        public static func term(for id: ShortcutKit.Epic.ID) -> SearchTerm {
            SearchTerm("epic:\(id.rawValue)", operatorName: "epic")
        }
    }

    /// `workflow:<identifier>`: stories in a workflow, by ``Workflow/ID``. Shortcut's web app lists this operator, and
    /// its help article does not. Accepted by stories.
    public enum Workflow: SearchOperator {
        public typealias Value = ShortcutKit.Workflow.ID
        public static let operatorName = "workflow"

        public static func term(for id: ShortcutKit.Workflow.ID) -> SearchTerm {
            SearchTerm("workflow:\(id.rawValue)", operatorName: "workflow")
        }
    }

    /// `type:feature`, `type:bug` or `type:chore`: stories of a kind. Accepted by stories.
    ///
    /// Shortcut allows one type filter per query, so a search with two that are not negated throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public enum StoryType: SearchOperator {
        public typealias Value = Story.Kind
        public static let operatorName = "type"

        public static func term(for kind: Story.Kind) -> SearchTerm {
            SearchTerm("type:\(kind.rawValue)", operatorName: "type")
        }
    }

    /// `estimate:`: stories with a point value, such as `estimate:4`. Accepted by stories.
    public enum Estimate: SearchOperator {
        public typealias Value = Int
        public static let operatorName = "estimate"

        public static func term(for points: Int) -> SearchTerm {
            SearchTerm("estimate:\(points)", operatorName: "estimate")
        }
    }

    /// `is:backlog`, `is:started`, `is:unstarted` or `is:done`: what is in any workflow state of that category. Accepted
    /// by stories and epics.
    ///
    /// Shortcut's help article lists `unstarted`, `started` and `done` only. `backlog` is accepted too, and it finds
    /// stories in a backlog state. An epic workflow has no backlog state, so `backlog` finds no epics.
    public enum Progress: String, SearchOperator, Sendable, Hashable {
        case backlog
        case started
        case unstarted
        case done

        public typealias Value = Self
        public static let operatorName = "is"

        public static func term(for value: Self) -> SearchTerm {
            SearchTerm("is:\(value.rawValue)", operatorName: "is")
        }
    }

    /// `has:`: what has something, such as `has:comment` or `has:deadline`. Accepted by stories, epics and iterations,
    /// each of which has its own list of what it can have.
    public enum Has: String, SearchOperator, Sendable, Hashable {
        case owner
        case team
        case epic
        case objective
        case comment
        case task
        case label
        case deadline
        case attachment
        case pullRequest = "pr"
        case branch
        case commit

        /// `has:iteration`. Shortcut's web app lists it, and its help article does not.
        case iteration

        /// `has:external-link`. Shortcut's web app lists it, and its help article does not.
        case externalLink = "external-link"

        /// `has:external-id`. Shortcut's web app lists it, and its help article does not.
        case externalID = "external-id"

        public typealias Value = Self
        public static let operatorName = "has"

        public static func term(for value: Self) -> SearchTerm {
            SearchTerm("has:\(value.rawValue)", operatorName: "has")
        }
    }

    /// `pr:`: stories with a pull request, by number or by address. Accepted by stories.
    public enum PullRequest: SearchOperator {
        public typealias Value = SearchPullRequest
        public static let operatorName = "pr"

        public static func term(for pullRequest: SearchPullRequest) -> SearchTerm {
            switch pullRequest {
            case .number(let number): SearchTerm("pr:\(number)", operatorName: "pr")
            case .url(let url): SearchTerm("pr:\(url.absoluteString)", operatorName: "pr")
            }
        }
    }

    /// `branch:`: stories with a branch of this name. Accepted by stories. A name that has whitespace in it
    /// makes the search throw ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public enum Branch: SearchOperator {
        public typealias Value = ShortcutKit.Branch.Full
        public static let operatorName = "branch"

        public static func term(for branch: ShortcutKit.Branch.Full) -> SearchTerm {
            let isInvalid = branch.name.contains(where: \.isWhitespace)

            return SearchTerm(
                "branch:\(branch.name)", operatorName: "branch",
                problem: isInvalid ? "a branch name must not contain whitespace" : nil)
        }
    }

    /// `commit:`: stories with a commit, by its full hash or by address. Accepted by stories.
    public enum Commit: SearchOperator {
        public typealias Value = SearchCommit
        public static let operatorName = "commit"

        public static func term(for commit: SearchCommit) -> SearchTerm {
            switch commit {
            case .hash(let hash):
                let isInvalid = hash.isEmpty || hash.contains(where: \.isWhitespace)

                return SearchTerm(
                    "commit:\(hash)", operatorName: "commit",
                    problem: isInvalid ? "a commit hash must not be empty or contain whitespace" : nil)

            case .url(let url):
                return SearchTerm("commit:\(url.absoluteString)", operatorName: "commit")
            }
        }
    }

    /// `external-link:`: stories with an external link to this address. Shortcut's web app lists this operator, and
    /// its help article does not, so what it matches is not documented. Accepted by stories.
    public enum ExternalLink: SearchOperator {
        public typealias Value = URL
        public static let operatorName = "external-link"

        public static func term(for url: URL) -> SearchTerm {
            SearchTerm("external-link:\(url.absoluteString)", operatorName: "external-link")
        }
    }
}

/// A pull request for the `pr:` operator: its number, or its address.
public enum SearchPullRequest: Sendable, Hashable, ExpressibleByIntegerLiteral {
    case number(Int)
    case url(URL)

    public init(integerLiteral value: Int) {
        self = .number(value)
    }
}

/// A commit for the `commit:` operator: its full hash, or its address.
public enum SearchCommit: Sendable, Hashable {
    case hash(String)
    case url(URL)
}

extension SearchFlags {
    /// `is:archived`: what is archived. Accepted by stories, epics and objectives.
    public enum Archived: SearchFlag { public static let term = SearchTerm("is:archived", operatorName: "is") }

    /// `is:unestimated`: stories with no point estimate. Accepted by stories.
    public enum Unestimated: SearchFlag { public static let term = SearchTerm("is:unestimated", operatorName: "is") }

    /// `is:blocked`: stories marked as blocked by another story. Accepted by stories.
    public enum Blocked: SearchFlag { public static let term = SearchTerm("is:blocked", operatorName: "is") }

    /// `is:blocker`: stories marked as blocking another story. Accepted by stories.
    public enum Blocker: SearchFlag { public static let term = SearchTerm("is:blocker", operatorName: "is") }

    /// `is:overdue`: stories and epics with a due date in the past, including a done one. Accepted by stories and epics.
    public enum Overdue: SearchFlag { public static let term = SearchTerm("is:overdue", operatorName: "is") }

    /// The docs the current member created. Accepted by docs, which take it as the `created_by_me` parameter and not
    /// as a term of the query, so this term is never sent.
    public enum CreatedByMe: SearchFlag { public static let term = SearchTerm("is:created-by-me", operatorName: "is") }

    /// The docs the current member follows. Accepted by docs, which take it as the `followed_by_me` parameter and not
    /// as a term of the query, so this term is never sent.
    public enum FollowedByMe: SearchFlag {
        public static let term = SearchTerm("is:followed-by-me", operatorName: "is")
    }
}
