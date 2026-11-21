import Foundation

extension Project {
    /// The mutations to make to a project. Every field starts as ``Mutation/unchanged``, so only the fields you set are
    /// sent.
    ///
    /// This covers every field the V4 update accepts, and no other. The fields the API lets you clear use
    /// ``NullableMutation``, and followers can be replaced as a whole or added to and removed from, which uses
    /// ``CollectionMutation``.
    @UpdateFields
    public struct Update: Sendable {
        /// The project's abbreviation, up to 63 characters. Clearing it removes the abbreviation.
        public var abbreviation: NullableMutation<String>

        /// Archives or unarchives the project.
        public var archived: Mutation<Bool>

        /// The project's color as a hex code such as `#6515dd`. Clearing it removes the color.
        public var color: NullableMutation<String>

        /// The days before the thermometer is shown.
        public var daysToThermometer: Mutation<Int>

        /// The project's description, up to 100,000 characters. Clearing it removes the description.
        public var description: NullableMutation<String>

        /// The members who follow the project, replaced as a whole or added to and removed from.
        public var followerIDs: CollectionMutation<Member.ID>

        /// The project's name, 1 to 2,048 characters.
        public var name: Mutation<String>

        /// Whether the project shows a thermometer.
        public var showThermometer: Mutation<Bool>

        /// The fields whose value breaks a limit the spec states, so the update is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if case .set(let name) = name, !(1...2_048).contains(name.unicodeScalars.count) {
                fields.append(.init(name: "name", reason: "must be 1 to 2,048 characters"))
            }

            if case .set(let abbreviation) = abbreviation, abbreviation.unicodeScalars.count > 63 {
                fields.append(.init(name: "abbreviation", reason: "must be at most 63 characters"))
            }

            if case .set(let color) = color, !Project.isHexColor(color) {
                fields.append(.init(name: "color", reason: "must be a hex code such as #6515dd"))
            }

            if case .set(let description) = description, description.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "description", reason: "must be at most 100,000 characters"))
            }

            return fields
        }
    }
}
