import Foundation

extension AgentSession {
    /// The changes to make to a session. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// Each field replaces the whole list, and setting an empty list clears it. This covers every field the V4 update
    /// accepts, and no other: the status, the dates and the closed reason are the API's to change.
    ///
    /// ```swift
    /// let update = AgentSession.Update(plan: .set([.init(content: "Read the Story", status: .inProgress)]))
    /// ```
    @UpdateFields
    public struct Update: Sendable {
        /// The agent's plan. It holds at most 100 steps, each of at most 2048 characters.
        public var plan: Mutation<[PlanItem]>

        /// The links shown with the session. It holds at most 20 links, each with a label of at most 128 characters,
        /// and no url appears twice.
        @Key("external_urls") public var externalURLs: Mutation<[ExternalURL]>

        /// The fields whose value is outside what the API accepts, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var violations: [ShortcutError.Field] = []

            if case .set(let plan) = plan {
                if plan.count > 100 {
                    violations.append(.init(name: "plan", reason: "must have at most 100 steps"))
                }

                if plan.contains(where: { $0.content.count > 2048 }) {
                    violations.append(.init(name: "plan", reason: "a step must be at most 2048 characters"))
                }
            }

            if case .set(let links) = externalURLs {
                if links.count > 20 {
                    violations.append(.init(name: "external_urls", reason: "must have at most 20 links"))
                }

                if links.contains(where: { $0.label.count > 128 }) {
                    violations.append(.init(name: "external_urls", reason: "a label must be at most 128 characters"))
                }

                if Set(links.map(\.url)).count != links.count {
                    violations.append(.init(name: "external_urls", reason: "a url must not appear twice"))
                }
            }

            return violations
        }
    }
}

extension AgentSession.Update {
    /// One step of the plan to show on a session.
    public struct PlanItem: Hashable, Sendable, Encodable {
        /// How far a step has got.
        public enum Status: String, Hashable, Sendable, Encodable {
            case pending
            case inProgress = "in_progress"
            case completed
            case cancelled = "canceled"
        }

        /// What the step is.
        public var content: String

        /// How far the step has got.
        public var status: Status

        public init(content: String, status: Status) {
            self.content = content
            self.status = status
        }
    }

    /// A link to show on a session, such as the pull request the agent opened.
    public struct ExternalURL: Hashable, Sendable, Encodable {
        /// The text the link is shown with.
        public var label: String

        /// Where the link goes.
        public var url: URL

        public init(label: String, url: URL) {
            self.label = label
            self.url = url
        }
    }
}
