import Foundation

extension Team {
    /// A team to create. The API needs a name, a mention name and at least one workflow; everything else is optional,
    /// and a field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let team = try await client.teams.create(
    ///     .init(name: "Platform", mentionName: "platform", workflowIDs: [workflow])
    /// )
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The team's name, 1 to 63 characters.
        public var name: String

        /// The name used to @mention the team: lower case letters, digits, `.`, `_` and `-`.
        public var mentionName: String

        /// The workflows to associate with the team, 1 to 100.
        public var workflowIDs: [Workflow.ID]

        /// How the team's stories age on the board.
        public var cardAgingMode: Team.CardAgingMode?

        /// Days an in-progress story can go without activity before it ages.
        public var cardAgingThresholdDays: Int?

        /// The team's color as a hex code such as `#6515dd`.
        public var color: String?

        /// The team's color from the API's fixed set.
        public var colorKey: Team.ColorKey?

        /// The workflow stories created in the team start in.
        public var defaultWorkflowID: Workflow.ID?

        /// The team's description, up to 4,096 characters.
        public var description: String?

        /// The members to add to the team.
        public var memberIDs: [Member.ID]?

        /// The fields whose value breaks a limit the spec states, so the team is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if !(1...63).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 63 characters"))
            }

            if !Team.isMentionName(mentionName) {
                fields.append(
                    .init(name: "mention_name", reason: "must be lower case letters, digits, '.', '_' or '-'"))
            }

            if !(1...100).contains(workflowIDs.count) {
                fields.append(.init(name: "workflow_ids", reason: "must hold 1 to 100 workflows"))
            }

            if let color, !Team.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if let description, description.unicodeScalars.count > 4_096 {
                fields.append(.init(name: "description", reason: "must be at most 4,096 characters"))
            }

            return fields
        }
    }

    /// Whether `value` is a `#` and six hex digits, which is what the API accepts for a team's color.
    static func isHexColor(_ value: String) -> Bool {
        value.wholeMatch(of: /#[a-fA-F0-9]{6}/) != nil
    }

    /// Whether `value` is what the API accepts as a mention name: one or more of `a-z`, `0-9`, `.`, `_` and `-`.
    static func isMentionName(_ value: String) -> Bool {
        value.wholeMatch(of: /[a-z0-9._-]+/) != nil
    }
}
