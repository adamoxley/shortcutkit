import Foundation

extension Team {
    /// The mutations to make to a team. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other. Members and workflows can be replaced as a whole,
    /// or added to and removed from, which uses ``CollectionMutation``. The fields the API lets you clear use
    /// ``NullableMutation``.
    @UpdateFields
    public struct Update: Sendable {
        /// Archives or unarchives the team.
        public var archived: Mutation<Bool>

        /// How the team's stories age. Clearing it turns card aging off.
        public var cardAgingMode: NullableMutation<Team.CardAgingMode>

        /// Days an in-progress story can go without activity before it ages. Clearing it removes the threshold.
        public var cardAgingThresholdDays: NullableMutation<Int>

        /// The team's color as a hex code such as `#6515dd`. Clearing it removes the color.
        public var color: NullableMutation<String>

        /// The team's color from the API's fixed set. Clearing it removes the color key.
        public var colorKey: NullableMutation<Team.ColorKey>

        /// The workflow stories created in the team start in. Clearing it removes the default.
        public var defaultWorkflowID: NullableMutation<Workflow.ID>

        /// The team's description, up to 4,096 characters.
        public var description: Mutation<String>

        /// The team's members, replaced as a whole or added to and removed from.
        public var memberIDs: CollectionMutation<Member.ID>

        /// The name used to @mention the team: lower case letters, digits, `.`, `_` and `-`.
        public var mentionName: Mutation<String>

        /// The team's name, 1 to 63 characters.
        public var name: Mutation<String>

        /// The workflows associated with the team, replaced as a whole or added to and removed from.
        public var workflowIDs: CollectionMutation<Workflow.ID>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...63).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 63 characters"))
            }

            if case .set(let mentionName) = mentionName, !Team.isMentionName(mentionName) {
                fields.append(
                    .init(name: "mention_name", reason: "must be lower case letters, digits, '.', '_' or '-'"))
            }

            if case .set(let color) = color, !Team.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 4_096 {
                fields.append(.init(name: "description", reason: "must be at most 4,096 characters"))
            }

            return fields
        }
    }
}
