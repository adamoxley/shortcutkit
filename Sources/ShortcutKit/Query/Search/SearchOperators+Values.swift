import Foundation

/// An operator whose value is a member's mention name, written as `name:mention`.
public protocol SearchMentionOperator: SearchOperator where Value == String {
    /// The operator as Shortcut writes it.
    static var operatorName: String { get }
}

extension SearchMentionOperator {
    public static func term(for mention: String) -> SearchTerm {
        let isInvalid = mention.isEmpty || mention.contains(where: \.isWhitespace)

        return SearchTerm(
            "\(operatorName):\(mention)",
            operatorName: operatorName,
            problem: isInvalid ? "a mention name must not be empty or contain whitespace" : nil)
    }
}

extension SearchOperators {
    /// `owner:<mention name>`: what is owned by a member, by the member's mention name without the `@`. Accepted by
    /// stories and epics.
    ///
    /// A name that is empty or has whitespace in it makes the search throw ``ShortcutError/validation(fields:response:)``
    /// before anything is sent.
    public enum Owner: SearchMentionOperator { public static let operatorName = "owner" }

    /// `requester:<mention name>`: what was requested by a member, by the member's mention name without the `@`.
    /// Accepted by stories and epics.
    public enum Requester: SearchMentionOperator { public static let operatorName = "requester" }

    /// `id:`: the one entity with this identifier. The filter takes the identifier type of the resource it searches,
    /// such as `Story.ID`. Accepted by stories, epics, iterations and objectives.
    public enum EntityID: SearchOperator {
        public typealias Value = Int

        public static func term(for id: Int) -> SearchTerm {
            SearchTerm("id:\(id)", operatorName: "id")
        }
    }

    /// `type:feature`, `type:bug` or `type:chore`: stories of a kind. Accepted by stories.
    ///
    /// Shortcut allows one type filter per query, so a search with two that are not negated throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public enum StoryType: SearchOperator {
        public typealias Value = Story.Kind

        public static func term(for kind: Story.Kind) -> SearchTerm {
            SearchTerm("type:\(kind.rawValue)", operatorName: "type")
        }
    }

    /// `estimate:`: stories with a point value, such as `estimate:4`. Accepted by stories.
    public enum Estimate: SearchOperator {
        public typealias Value = Int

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

        public static func term(for value: Self) -> SearchTerm {
            SearchTerm("is:\(value.rawValue)", operatorName: "is")
        }
    }

    /// `has:`: stories that have something, such as `has:comment` or `has:deadline`. Accepted by stories.
    public enum Has: String, SearchOperator, Sendable, Hashable {
        case owner
        case epic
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

        public static func term(for value: Self) -> SearchTerm {
            SearchTerm("has:\(value.rawValue)", operatorName: "has")
        }
    }

    /// `pr:`: stories with a pull request, by number or by address. Accepted by stories.
    public enum PullRequest: SearchOperator {
        public typealias Value = SearchPullRequest

        public static func term(for pullRequest: SearchPullRequest) -> SearchTerm {
            switch pullRequest {
            case .number(let number): SearchTerm("pr:\(number)", operatorName: "pr")
            case .url(let url): SearchTerm("pr:\(url.absoluteString)", operatorName: "pr")
            }
        }
    }

    /// `branch:`: stories with a branch of this name. Accepted by stories. A name that is empty or has whitespace in it
    /// makes the search throw ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public enum Branch: SearchOperator {
        public typealias Value = String

        public static func term(for name: String) -> SearchTerm {
            let isInvalid = name.isEmpty || name.contains(where: \.isWhitespace)

            return SearchTerm(
                "branch:\(name)", operatorName: "branch",
                problem: isInvalid ? "a branch name must not be empty or contain whitespace" : nil)
        }
    }

    /// `commit:`: stories with a commit, by its full hash or by address. Accepted by stories.
    public enum Commit: SearchOperator {
        public typealias Value = SearchCommit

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
}
